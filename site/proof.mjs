import {chromium} from 'playwright-core';
import assert from 'node:assert/strict';
import {preview} from 'astro';
const server=await preview({server:{host:'127.0.0.1',port:4567}});
const browser=await chromium.launch({channel:'chrome'});
try {
  const page=await browser.newPage();
  const url=`http://127.0.0.1:${server.port}/4d-demo-archiveworks-ai/`;
  await page.goto(url);
  for(const width of [390, 768, 1440]){
    await page.setViewportSize({width,height:940});
    assert(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth));
    assert(await page.evaluate(()=>[...document.images].every(img=>img.naturalWidth>0)));
    await page.getByText('Exposure',{exact:true}).click();
    assert(await page.locator('#dark-shot').isVisible());
    await page.getByText('Collection',{exact:true}).click();
    assert(await page.locator('#desk-shot').isVisible());
  }
  await page.evaluate(()=>scrollTo(0,0));
  await page.screenshot({path:'../evidence/exhibition.png'});
  await page.pdf({path:'public/ArchiveWorks.pdf',printBackground:true,preferCSSPageSize:true});
  for (const href of await page.locator('a[href$=".pdf"]').evaluateAll(nodes=>nodes.map(n=>n.href))){
    if (href.endsWith('ArchiveWorks.pdf') && !process.env.CHECK_BROCHURE) continue;
    const response=await page.request.get(href);
    assert.equal((await response.body()).subarray(0,5).toString(),'%PDF-');
  }
} finally {
  await browser.close();
  await server.stop();
}
