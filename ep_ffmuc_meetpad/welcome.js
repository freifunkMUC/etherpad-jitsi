'use strict';
// New pads start with welcome.html. padDefaultContent puts its plain text into revision 0 (also the
// fallback); padLoad, awaited at the end of pad creation before any client gets the pad, replaces that
// untouched revision 0 with the HTML. Pads created with their own text (import, API) stay as they are.

const fs = require('fs');
const path = require('path');
const log4js = require('ep_etherpad-lite/node_modules/log4js');
const importHtml = require('ep_etherpad-lite/node/utils/ImportHtml');

const logger = log4js.getLogger('ep_ffmuc_meetpad');
const html = fs.readFileSync(path.join(__dirname, 'welcome.html'), 'utf8');
const plain = html
    .replace(/<br\s*\/?>\s*/gi, '\n')
    .replace(/<[^>]+>/g, '')
    .replace(/^\s+|\s+$/g, '');
const pending = new Set();

exports.padDefaultContent = async (hookName, ctx) => {
  ctx.content = plain;
  pending.add(ctx.pad.id);
};

exports.padLoad = async (hookName, {pad}) => {
  if (!pending.delete(pad.id) || pad.head !== 0) return;
  try {
    await importHtml.setPadHTML(pad, html);
  } catch (err) {
    logger.error(`welcome text as HTML failed, plain text stays: ${err && err.message}`);
  }
};
