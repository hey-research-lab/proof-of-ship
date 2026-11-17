/*
 * ERC-8021 attribution for Base. Every transaction this page sends on Base (8453) ends with HEY's Base builder code as
 * an ERC-8021 schema-0 data suffix, so Base credits the activity to HEY; on any other chain (Robinhood Chain, NEAR) the
 * calldata is exactly the call. The contract reads its ABI arguments and ignores the trailing bytes.
 *
 * Schema 0 is the codes joined by "," in ASCII, their byte length (1 byte), the schema id 0 (1 byte) and the 16-byte
 * marker 0x8021…8021: the same bytes as `ox/erc8021` `Attribution.toDataSuffix({ codes: [code] })`, which HEY's worker
 * uses (test/page/attribution.mjs pins them).
 */
export const BASE_CHAIN_ID = 8453;
/** HEY's Base builder code, from Base Dashboard. A public value. */
export const BASE_BUILDER_CODE = 'bc_h55p2n9l';
const MARKER = '80218021802180218021802180218021';

/** The ERC-8021 schema-0 suffix for `codes` (printable ASCII, no commas, at most 255 bytes together), as 0x-hex. */
export function erc8021Schema0Suffix(codes) {
  const joined = codes.join(',');
  if (!codes.length || codes.some((c) => !/^[\x21-\x2b\x2d-\x7e]+$/.test(c)) || joined.length > 255) throw new Error('ERC-8021: bad builder code');
  const hex = (n) => n.toString(16).padStart(2, '0');
  return `0x${[...joined].map((ch) => hex(ch.charCodeAt(0))).join('')}${hex(joined.length)}00${MARKER}`;
}

/** The data suffix a transaction on `chainId` carries: HEY's builder code on Base, nothing anywhere else. */
export const dataSuffixFor = (chainId) => (Number(chainId) === BASE_CHAIN_ID ? erc8021Schema0Suffix([BASE_BUILDER_CODE]) : undefined);
