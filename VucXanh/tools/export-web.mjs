import { spawnSync } from 'node:child_process';
import { copyFileSync, cpSync, existsSync, mkdirSync, mkdtempSync, readFileSync, readdirSync, renameSync, rmSync, unlinkSync, writeFileSync } from 'node:fs';
import { basename, dirname, isAbsolute, join, relative, resolve, sep } from 'node:path';
import { fileURLToPath } from 'node:url';
import { gzipSync } from 'node:zlib';

const toolDirectory = dirname(fileURLToPath(import.meta.url));
const project = dirname(toolDirectory);
const output = resolve(process.argv[2] ?? join(project, 'build', 'web'));
const outputFromProject = relative(project, output);
const buildRoot = join(project, 'build');
const outputFromBuild = relative(buildRoot, output);
const inside = (path) => !isAbsolute(path) && path !== '..' && !path.startsWith(`..${sep}`);
if (inside(outputFromProject) && (!inside(outputFromBuild) || outputFromBuild === '')) {
  throw new Error('Choose an output directory under VucXanh/build/ or outside the Godot project.');
}
if (existsSync(output)) throw new Error(`Output already exists: ${output}. Choose a fresh directory.`);

const godot = process.argv[3] ? resolve(process.argv[3]) : (process.env.GODOT_BIN || 'godot');
const version = spawnSync(godot, ['--version'], { encoding: 'utf8' });
if (version.error) throw version.error;
if (!version.stdout?.startsWith('4.7.2.stable.official')) {
  throw new Error(`Install Godot 4.7.2 and its export templates. Found: ${version.stdout?.trim() || 'unknown'}`);
}

function runGodot(staged, ...args) {
  const result = spawnSync(godot, ['--headless', '--path', staged, ...args], { stdio: 'inherit' });
  if (result.error) throw result.error;
  if (result.status !== 0) throw new Error(`Godot ${args[0]} exited with ${result.status ?? result.signal}`);
}

function replaceRequired(source, from, to) {
  if (!source.includes(from)) throw new Error(`Godot export format changed near: ${from}`);
  return source.replace(from, to);
}

function prepareSite(dist) {
  const wasmPath = join(dist, 'index.wasm');
  const wasm = readFileSync(wasmPath);
  const wasmGzip = gzipSync(wasm, { level: 9 });
  const jsPath = join(dist, 'index.js');
  const js = readFileSync(jsPath, 'utf8');
  // Stream the compressed bytes through the browser before passing them to Godot's loader.
  writeFileSync(jsPath, replaceRequired(js,
    'loadPromise = preloader.loadPromise(`${loadPath}.wasm`, size, true);',
    [
      'loadPromise = preloader.loadPromise(`${loadPath}.wasm-gzip.bin`, size, true)',
      "    .then((response) => new Response(response.body.pipeThrough(new DecompressionStream('gzip')), {",
      "        headers: { 'Content-Type': 'application/wasm' },",
      '    }));',
    ].join('\n')));

  const htmlPath = join(dist, 'index.html');
  let html = readFileSync(htmlPath, 'utf8');
  html = replaceRequired(html, `"index.wasm":${wasm.length}`, `"index.wasm":${wasmGzip.length}`);
  html = replaceRequired(html, 'const missing = Engine.getMissingFeatures({',
    `if (typeof DecompressionStream === 'undefined') {
        displayFailureNotice('Hãy mở bằng Chrome, Edge hoặc Firefox phiên bản mới để chơi.');
        return;
    }
    const missing = Engine.getMissingFeatures({`);
  html = html.replace('lang="en"', 'lang="vi"')
    .replace('user-scalable=no, ', '')
    .replace('<title>Vực Xanh</title>', '<title>Vực Xanh · Chơi thử</title>')
    .replace('background-color: #242424;', 'background-color: #09252a;')
    .replace('</style>', '#status-title { color: #e8ebe1; font: 600 clamp(2rem, 7vw, 4rem) system-ui; margin: 0; }\n#status-progress { accent-color: #69caba; }\n</style>')
    .replace('Your browser does not support the canvas tag.', 'Trình duyệt này không hỗ trợ canvas.')
    .replace('Your browser does not support JavaScript.', 'Bật JavaScript để chơi Vực Xanh.')
    .replace(/<img id="status-splash"[^>]*>/, '<p id="status-title">Vực Xanh</p>\n<p>Đang tải bản chơi thử 3D</p>')
    .replace('<progress id="status-progress">', '<progress id="status-progress" aria-label="Tiến độ tải game">')
    .replace('The following features required to run Godot projects on the Web are missing:', 'Trình duyệt thiếu tính năng cần để chạy game. Thử Chrome hoặc Edge phiên bản mới:')
    .replace('An unknown error occurred.', 'Có lỗi khi tải game. Thử tải lại trang.');
  writeFileSync(htmlPath, html);
  writeFileSync(join(dist, 'index.wasm-gzip.bin'), wasmGzip);
  unlinkSync(wasmPath);
  copyFileSync(join(toolDirectory, 'audit-no-pointer-lock.html'), join(dist, 'audit-no-pointer-lock.html'));
  for (const name of ['godot-license.txt', 'godot-third-party.txt']) {
    copyFileSync(join(toolDirectory, 'licenses', name), join(dist, name));
  }
  copyFileSync(join(project, 'assets', 'fonts', 'OFL.txt'), join(dist, 'noto-ofl.txt'));
}

mkdirSync(dirname(output), { recursive: true });
const temp = mkdtempSync(join(dirname(output), '.vuc-xanh-web-'));
try {
  const staged = join(temp, 'project');
  const dist = join(temp, 'dist');
  const excluded = new Set(['.git', '.godot', 'build', 'scratch', 'tools']);
  mkdirSync(staged);
  for (const entry of readdirSync(project)) {
    if (excluded.has(entry)) continue;
    cpSync(join(project, entry), join(staged, entry), {
      recursive: true,
      filter: (file) => !excluded.has(basename(file)),
    });
  }
  mkdirSync(dist);
  runGodot(staged, '--import', '--no-progress');
  const configPath = join(staged, 'project.godot');
  let config = readFileSync(configPath, 'utf8').replace('"Forward Plus"', '"GL Compatibility"');
  config = replaceRequired(config, '[rendering]', '[rendering]\n\nrenderer/rendering_method="gl_compatibility"');
  writeFileSync(configPath, config);
  runGodot(staged, '--export-release', 'Web', join(dist, 'index.html'));
  prepareSite(dist);
  renameSync(dist, output);
  console.log(`Web playtest ready: ${output}`);
} finally {
  rmSync(temp, { recursive: true, force: true });
}
