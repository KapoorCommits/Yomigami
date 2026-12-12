-- SPDX-License-Identifier: AGPL-3.0-or-later
-- Render through the real UI manager. Direct paintTo() calls cannot detect
-- a new framebuffer that never gets sent to the e-ink panel.
local app=...
local UI=require('ui/uimanager')
local original=UI._refresh
local full,regions=false,{}
function UI:_refresh(mode,region,...)
    original(self,mode,region,...)
    for _,entry in ipairs(self._refresh_stack) do
        local r=entry.region
        regions[#regions+1]=r.w..'x'..r.h
        if r.x==0 and r.y==0 and r.w>=app.w and r.h>=app.h then full=true end
    end
end
local function tap(view,x,y)
    assert(UI:getTopmostVisibleWidget()==view)
    full=false;regions={}
    view:onTap(nil,{pos={x=x,y=y}})
    UI:forceRePaint()
    return UI:getTopmostVisibleWidget()
end
local function hit(view,id)
    for _,h in ipairs(view.hits)do
        if h.id==id then return tap(view,h.x+math.floor(h.w/2),h.y+math.floor(h.h/2))end
    end
    error('missing control '..id)
end
local failed={}
UI:forceRePaint()
for _,motion in ipairs({true,false,true})do
    app.state.animation=motion
    for _,kind in ipairs({'Manga','Books'})do
        local view=tap(app,app.w-app:s(kind=='Manga' and 269 or 180),app:s(52))
        assert(view.owner==app and (not not view.book_mode)==(kind=='Books'))
        print(kind,tostring(motion),table.concat(regions,','))
        if not full then failed[#failed+1]=kind..' '..table.concat(regions,',')end
        local title
        local input=app.input
        app.input=function(_,name)title=name end
        hit(view,kind=='Manga' and 'search' or 'gutenberg')
        app.input=input
        assert(title and title:find('Search'))
        assert(hit(view,'close')==app and full)
    end
end
UI._refresh=original
assert(#failed==0,'Incomplete catalog refresh: '..table.concat(failed,' / '))
print('PASS Manga and Books taps, search callbacks, close and reopen with motion on and off')
