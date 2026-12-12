local app=...
local R=require('requests')
local D=require('discover')
local UI=require('ui/uimanager')
local BB=require('ffi/blitbuffer')
local m={title='Test series',id='m',source_id='test'}
local chapters={}
for i=1,12 do chapters[i]={id='c'..i,chapter_number=i,title='Chapter '..i} end
local original=R.send
R.send=function(_,root,path,method,body,done)
    if path:match('/chapters$') then done(true,chapters) else done(true,{}) end
end
local results=D:new{owner=app,query='Test',results={m}}
UI:show(results)
local function hit(view,id)
    local bb=BB.new(app.w,app.h,BB.TYPE_BB8)
    view:paintTo(bb);bb:free()
    for _,h in ipairs(view.hits)do if h.id==id then h.fn();return end end
    error('Missing action '..id)
end
app.state.queue={};app.state.queue_paused=true
hit(results,'item-1')
local series=UI:getTopmostVisibleWidget()
hit(series,'batch')
assert(#app.state.queue==5 and app.state.queue[5].chapter.id=='c5')
UI:getTopmostVisibleWidget():onClose()
hit(series,'item-1')
assert(#app.state.queue==5)
UI:getTopmostVisibleWidget():onClose()
hit(series,'batch')
assert(#app.state.queue==10 and app.state.queue[10].chapter.id=='c10')
local progress=UI:getTopmostVisibleWidget()
app.state.queue[1].status='failed'
hit(progress,'retry')
assert(app.state.queue[1].status=='queued' and #app.state.queue==10)
progress:onClose()
series:onClose()
assert(UI:getTopmostVisibleWidget()==results and results.query=='Test')
results:onClose()
R.send=original
print('PASS next five, skipped queued chapters, scoped retry and return to results')
