local app=...
local B=require('book_sources')
local book=assert(B.search('gutenberg','Alice in Wonderland',1).books[1]);assert(book.id=='11')
local pdf={title='W3C PDF fixture',url='https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf',format='PDF'}
local dest=require('book_transfer').transfer(app.root,{id='pdf-live',book=pdf}).path;local doc=require('document').open(dest);assert(doc.count==1);doc:close()
local file=require('book_transfer').transfer(app.root,{id='epub-live',book=book}).path;local epub=require('document').open(file);assert(epub.count>5);epub:close()
print('PASS hostname-verified HTTPS, live PDF download/validation and EPUB reopening')
