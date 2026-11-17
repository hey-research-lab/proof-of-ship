#!/usr/bin/env node
// The page's ERC-8021 suffix (app/attribution.js): HEY's Base builder code on Base only, byte for byte what
// `ox/erc8021` `Attribution.toDataSuffix({ codes: ['bc_h55p2n9l'] })` returns (ox 0.14.44, as HEY's worker builds it).
//   node test/page/attribution.mjs
import { BASE_BUILDER_CODE, dataSuffixFor, erc8021Schema0Suffix } from '../../app/attribution.js';

const OX_VECTOR = '0x62635f68353570326e396c0b0080218021802180218021802180218021';
let failures = 0;
const check = (ok, what) => { console.log(`${ok ? 'ok  ' : 'FAIL'} ${what}`); if (!ok) failures++; };
const throws = (f) => { try { f(); return false; } catch { return true; } };

check(BASE_BUILDER_CODE === 'bc_h55p2n9l', 'the builder code is HEY\'s, bc_h55p2n9l');
check(erc8021Schema0Suffix([BASE_BUILDER_CODE]) === OX_VECTOR, 'the schema-0 suffix matches ox/erc8021');
check(dataSuffixFor(8453) === OX_VECTOR, 'Base (8453) carries the suffix');
check(dataSuffixFor('8453') === OX_VECTOR, 'a chain id given as a string reads the same');
for (const id of [4663, 397, 1, 46630, 84532, 0, undefined]) check(dataSuffixFor(id) === undefined, `chain ${id} carries nothing`);
check(erc8021Schema0Suffix(['a', 'b']) === '0x612c62030080218021802180218021802180218021', 'two codes are joined by a comma');
check(throws(() => erc8021Schema0Suffix([])), 'no code is refused');
check(throws(() => erc8021Schema0Suffix(['a,b'])), 'a code with a comma is refused');
check(throws(() => erc8021Schema0Suffix(['bc_é'])), 'a non-ASCII code is refused');
check(throws(() => erc8021Schema0Suffix(['x'.repeat(256)])), 'codes over 255 bytes are refused');

console.log(failures ? `\n${failures} failed` : '\nall passed');
process.exit(failures ? 1 : 0);
