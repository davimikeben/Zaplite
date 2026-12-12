# Score! Hero v4.740 — RE report (libHero.so, arm64)

## Base obtained
- Source: apk.cafe signed filesincloud URL (user-provided). ZIP 184,540,872 bytes.
- Contents: `Score_Hero-4.740.apk` (base, 29MB), `config.arm64_v8a.apk` (`libHero.so` 10,160,304 B, stripped, BuildID 0a77b81ca5123f32d9f95470b11c9fe313b1c74b), `InstallTimePack.apk` (assets/data/*.pak, 142MB), `config.en.apk`, `config.xxhdpi.apk`.
- Package confirmed via Play Store: `com.firsttouchgames.story` = Score! Hero, First Touch Games Ltd.

## Tooling (main agent, after delegated subagent returned empty twice with no files)
- python3.13 (apt), binutils 2.44, python3-capstone 5.0.7 (apt).
- Custom scripts: string VA scan, .rela.dyn addend scan, Capstone ADRP+ADD xref scan over `.text` (VA 0x1f3110, size 0x4c5b20). NOTE: capstone needs `skipdata=True` and `.byte` guard, otherwise scan stops at first invalid word (explains initial 0 hits).

## Currency strings (VA == file offset in first LOAD segment)
| String | VA |
|---|---|
| CoinContainer | 0x89090 |
| Currency | 0x8a86c / 0xb4afc |
| VideoRewardCurrencyMax | 0x8f9d7 |
| VideoRewardCurrencyMin | 0xa4690 |
| KicksBalance | 0xb1469 |
| CFECurrencyGainEffect | 0xbf38b |
| Coins | 0xceae0 |

No direct 8-byte pointers and no exact-VA relocations to these strings; nearest reloc addends point inside the string blob (e.g. Coins struct reloc @0x6fa7a0 addend 0xceafb, CoinContainer struct @0x6fa848 addend 0x8909e, KicksBalance @0x6d9450 addend 0xb1487) — i.e. class/property registration tables.

## Code xrefs found (ADRP+ADD, verified disassembly)
- `0x282614` add -> CFECurrencyGainEffect string
- `0x2f8dcc` add -> "Coins" string, then `mov x0,x19; bl 0x5678b4` — **UI widget lookup by name** (returns float vec4 s0-s3, element rect), not a balance getter.
- `0x2f91c4` add -> "Coins" string, inside a UI-construction function (starts 0x2f9044, builds widgets via 0x55xxxx helpers, w1=#0x28/40) — adds the "Coins" label; not a balance getter.
- `0x3ba83c` add -> CoinContainer registration struct.

Candidate lead (UNVERIFIED): at 0x2f8de0 `ldrsw x0,[x19,#0x58c]` followed by `bl 0x3159cc` — a signed field at this+0x58c is consumed right after the Coins widget lookup; could be a count/balance field, but not proven.

## Conclusion
No confident patch point identified with lightweight tooling. The obvious string xrefs are UI, not the currency getter/spender. Fabricating offsets would be wrong.

## Next steps (in order of reliability)
1. Ghidra headless (JDK 21 + Ghidra ~400MB) decompile: xrefs to structs @0x6fa7a0/0x6fa848, function 0x5678b4 callers, and trace field this+0x58c / profile-save accessors to find getCoins/spendCoins.
2. Or dynamic analysis: run arm64 emulator/emulator-free device build, Frida/GameGuardian watch on coin changes to find the in-memory address/field, then map back to a static patch (MOVZ return / NOP deduction) in libHero.so.
3. Resigning: all 5 splits must be re-signed with one keystore (zipalign+apksigner). Presence of `libpairipcore.so`/`libsigner.so` (signature/Play-Integrity checks) means a re-signed build may be rejected by the game/server even with a correct patch — test on device required.
