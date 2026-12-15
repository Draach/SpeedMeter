// Runs tools/smoke.lua (the addon against a fake WoW API) in a Lua VM, once
// per client language and once from 0.1.0 saved data. Usage:  node tools/smoke.js
// Note: the VM is Lua 5.3 (fengari) while WoW runs 5.1; check.js covers 5.1 syntax.
const fs = require('fs');
const path = require('path');
const { lua, lauxlib, lualib, to_luastring, to_jsstring } = require('fengari');

const ADDON = 'SpeedMeter';
const ROOT = path.resolve(__dirname, '..', ADDON);
const toc = fs.readFileSync(path.join(ROOT, `${ADDON}.toc`), 'utf8')
  .split(/\r?\n/).map((l) => l.trim()).filter((l) => l && !l.startsWith('#'));
const harness = fs.readFileSync(path.join(__dirname, 'smoke.lua'), 'utf8');

function setString(L, name, value) {
  lua.lua_pushstring(L, to_luastring(value));
  lua.lua_setglobal(L, to_luastring(name));
}

function run(locale, seed) {
  const L = lauxlib.luaL_newstate();
  lualib.luaL_openlibs(L);
  lua.lua_newtable(L); // SOURCES
  lua.lua_newtable(L); // TOC
  toc.forEach((file, i) => {
    const src = fs.readFileSync(path.join(ROOT, ...file.split('\\')), 'utf8');
    lua.lua_pushstring(L, to_luastring(src));
    lua.lua_setfield(L, -3, to_luastring(file));
    lua.lua_pushstring(L, to_luastring(file));
    lua.lua_rawseti(L, -2, i + 1);
  });
  lua.lua_setglobal(L, to_luastring('TOC'));
  lua.lua_setglobal(L, to_luastring('SOURCES'));
  setString(L, 'LOCALE', locale);
  setString(L, 'SEED', seed);

  const status = lauxlib.luaL_loadbuffer(L, to_luastring(harness), null, to_luastring('@smoke.lua'))
    || lua.lua_pcall(L, 0, 0, 0);
  if (status !== lua.LUA_OK) {
    console.log(`ERROR (${locale}/${seed}): ${to_jsstring(lua.lua_tostring(L, -1))}`);
    return 1;
  }
  lua.lua_getglobal(L, to_luastring('FAILURES'));
  return lua.lua_tointeger(L, -1);
}

const failures = ['enUS', 'esMX', 'esES', 'ptBR', 'deDE'].reduce((n, loc) => n + run(loc, 'new'), 0)
  + run('esMX', 'v1');
console.log(failures ? `${failures} failure(s).` : 'Smoke test passed.');
process.exit(failures ? 1 : 0);
