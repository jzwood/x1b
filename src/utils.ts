import process from "node:process";
import { Buffer } from "node:buffer";

export function esc(code: string): string {
  return "\x1b" + code;
}

export function cmd(...codes: string[]) {
  return process.stdin.write(codes.map(esc).join(""));
}

export function getScreenSize() {
  const { columns, rows } = Deno.consoleSize();
  return { columns, rows };
}

export function equal(b1: Buffer, b2: Buffer) {
  return Buffer.compare(b1, b2) === 0;
}

export function clamp(lo: number, val: number, hi: number): number {
  return Math.max(lo, Math.min(val, hi));
}

export function range<T>(n: number, f: T | number = 0) {
  return Array(n).fill(f);
}

export function maxBy<T>(arr: T[], fn: (x: T) => number): number {
  return arr.reduce((acc, x) => Math.max(acc, fn(x)), 0);
}

export function sumBy<T>(arr: T[], fn: (x: T) => number): number {
  return arr.reduce((acc, x) => acc + fn(x), 0);
}

//export function chunkEvery<T>(arr: T[], count: number, acc: T[][] = []): T[][] {
//if (arr.length === 0) return acc
//const head: T[] = arr.slice(0, count)
//const tail: T[] = arr.slice(count)
//return chunkEvery(tail, count, [...acc, head])
//}


export function chunkEvery(
  str: string,
  count: number,
  acc: string[] = [],
): string[] {
  if (str.length === 0) return acc;
  const head = str.slice(0, count);
  const tail = str.slice(count);
  return chunkEvery(tail, count, [...acc, head]);
}

// ROC: NA
export function endJoin<A>(left: A, middle: A[], right: A): A[] {
  middle.unshift(left);
  middle.push(right);
  return middle;
}

export function freeze<T extends object>(obj: T): Readonly<T> {
  return Object.freeze(obj);
}


export function clone<T extends object>(obj: T): T {
  return structuredClone(obj);
}

export type RGB = [number, number, number];
function isRGB(value: unknown): value is RGB {
  return Array.isArray(value) && value.length === 3 &&
    !value.some(Number.isNaN);
}

// ROC: NA
export function eqRGB(rgb1: RGB | null, rgb2: RGB | null): boolean {
  if (rgb1 == null && rgb2 == null) return true;

  if (isRGB(rgb1) && isRGB(rgb2)) {
    const [r1, g1, b1] = rgb1;
    const [r2, g2, b2] = rgb2;
    return r1 === r2 && g1 === g2 && b1 === b2;
  }

  return false;
}

//export function eq<A, B>(a: A, b: B) : boolean {
//const ta = typeof a
//const tb = typeof b
//if (ta !== tb) return false
//return true
//}

// ROC: DONE
export function hexToRGB(hex: string): null | RGB {
  const is3digit = hex.replace("#", "").length === 3;
  const rgb = hex
    .replace("#", "")
    .split("")
    .map((c) => (is3digit ? c + c : c))
    .join("")
    .match(/.{1,2}/g)
    ?.map((rgb) => parseInt(rgb, 16));

  return isRGB(rgb) ? rgb : null;
}

//export function merge<T extends object>(parent: T, child: T): T {
//return Object.assign(
//clone(parent),
//clean(child),
//) as T;
//}

//function clean<T extends object>(obj: T): Partial<T> {
//return Object.fromEntries(
//Object.entries(obj).filter(([, value]) => value != null && value !== ""),
//) as Partial<T>;
//}

//export function throttle(fn: Function, delay: number) {
//let time = 0;
//return function (...args: any[]) {
//let now = Date.now();
//if (now - time >= delay) {
//fn.apply(this, args);
//time = now;
//}
//};
//}

//export function debounce(func: Function, delay: number): Function {
//let timeout: ReturnType<typeof setTimeout>;
//return function <A>(...args: any[]) {
//clearTimeout(timeout);
//timeout = setTimeout(() => {
//func.apply(this as any, args);
//}, delay);
//};
//}
