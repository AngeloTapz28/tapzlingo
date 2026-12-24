// Turns KanjiVG stroke data into assets/content/strokes.json, for every single
// character the lessons teach. Run it after adding characters:
//   node tool/make_strokes.mjs path/to/kanjivg-YYYYMMDD.xml.gz
// The file comes from https://github.com/KanjiVG/kanjivg/releases
import { readFileSync, writeFileSync } from 'node:fs';
import { gunzipSync } from 'node:zlib';

const read = (name) =>
  JSON.parse(readFileSync(new URL(`../assets/content/${name}`, import.meta.url)));
const xml = gunzipSync(readFileSync(process.argv[2])).toString();

const characters = [
  ...read('curriculum.json').units.flatMap((unit) =>
    unit.lessons.flatMap((lesson) => (lesson.kana ?? []).map(([c]) => c)),
  ),
  ...Object.values(read('kanji.json').lessons).flat().map((k) => k.character),
].filter((c) => [...c].length === 1);

/** Follows an SVG path and returns closely spaced points along it. */
function trace(path) {
  const tokens = path.match(/[A-Za-z]|-?\d*\.?\d+(?:e-?\d+)?/g);
  const points = [];
  let [x, y, cx, cy, command] = [0, 0, 0, 0, ''];
  let i = 0;
  const number = () => Number(tokens[i++]);
  while (i < tokens.length) {
    if (/[A-Za-z]/.test(tokens[i])) command = tokens[i++];
    const relative = command === command.toLowerCase();
    const point = () => {
      const [px, py] = [number(), number()];
      return relative ? [x + px, y + py] : [px, py];
    };
    if ('Mm'.includes(command)) {
      [x, y] = point();
      points.push([x, y]);
      [cx, cy] = [x, y];
    } else if ('CcSs'.includes(command)) {
      const a = 'Cc'.includes(command) ? point() : [2 * x - cx, 2 * y - cy];
      const b = point();
      const end = point();
      for (let step = 1; step <= 24; step++) {
        const t = step / 24;
        const u = 1 - t;
        points.push(
          [0, 1].map(
            (k) =>
              u ** 3 * [x, y][k] + 3 * u * u * t * a[k] +
              3 * u * t * t * b[k] + t ** 3 * end[k],
          ),
        );
      }
      [cx, cy] = b;
      [x, y] = end;
    } else {
      throw new Error(`Unknown path command ${command}`);
    }
  }
  return points;
}

/** Keeps a point about every four units, and always the two ends. */
function thin(points) {
  const kept = [points[0]];
  let walked = 0;
  for (let i = 1; i < points.length; i++) {
    walked += Math.hypot(
      points[i][0] - points[i - 1][0], points[i][1] - points[i - 1][1],
    );
    if (walked >= 4 || i === points.length - 1) {
      kept.push(points[i]);
      walked = 0;
    }
  }
  return kept.flat().map((n) => Math.round(n * 10)).join(' ');
}

const strokes = {};
for (const character of characters) {
  const id = character.codePointAt(0).toString(16).padStart(5, '0');
  const start = xml.indexOf(`id="kvg:kanji_${id}"`);
  if (start < 0) throw new Error(`No strokes for ${character}`);
  const entry = xml.slice(start, xml.indexOf('</kanji>', start));
  strokes[character] = [...entry.matchAll(/ d="([^"]+)"/g)].map((match) =>
    thin(trace(match[1])),
  );
}
const lines = Object.entries(strokes).map(
  ([c, list]) => `    ${JSON.stringify(c)}: ${JSON.stringify(list)}`,
);
writeFileSync(
  new URL('../assets/content/strokes.json', import.meta.url),
  `{
  "credit": "Stroke data from KanjiVG by Ulrich Apel, http://kanjivg.tagaini.net, simplified to points. License: Creative Commons Attribution-ShareAlike 3.0, http://creativecommons.org/licenses/by-sa/3.0/",
  "size": 1090,
  "strokes": {
${lines.join(',\n')}
  }
}
`,
);
console.log(`${lines.length} characters`);
