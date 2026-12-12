-- SPDX-License-Identifier: AGPL-3.0-or-later
local app=...
local UI=require('ui/uimanager')
local R=require('requests')
local Device=require('device')
local function top()return UI:getTopmostVisibleWidget()end
local function tap(v,x,y)
    assert(top()==v)
    v:onTap(nil,{pos={x=x,y=y}})
    UI:forceRePaint()
    return top()
end
local function hit(view,id)
    for _,h in ipairs(view.hits)do
        if h.id==id then return tap(view,h.x+math.floor(h.w/2),h.y+math.floor(h.h/2))end
    end
    error('Missing '..id)
end
local original=R.send
local pending
R.send=function(_,root,path,method,body,callback) pending=callback end
UI:forceRePaint()
for _,kind in ipairs({'Manga','Books'})do
    local v=tap(app,app.w-app:s(kind=='Manga' and 269 or 180),app:s(52))
    local function search()
        local dialog=hit(v,kind=='Manga' and 'search' or 'gutenberg')
        for _,entry in ipairs(UI._window_stack)do
            if entry.widget.getInputText then dialog=entry.widget end
        end
        assert(dialog~=v and dialog.getInputText and dialog:isKeyboardVisible(),'Missing input dialog')
        return dialog
    end
    local dialog=search()
    assert(dialog:getInputText()=='')
    dialog.buttons[1][1].callback()
    UI:forceRePaint()
    assert(top()==v)
    dialog=search()
    dialog:setInputText('  Test  ')
    dialog.buttons[1][2].callback()
    UI:forceRePaint()
    assert(top()==v and v.query=='Test' and v.loading)
    local late=pending
    hit(v,'clear')
    late(true,{})
    assert(not v.query and not v.results and not v.loading)
    dialog=search()
    dialog:setInputText('Test')
    dialog.buttons[1][2].callback()
    local data=kind=='Manga' and {{{id='m',title='Test',source_id='sample'}},{},false} or {books={{title='Test',format='EPUB'}}}
    pending(true,data)
    UI:forceRePaint()
    assert(#v.results==1 and not v.loading)
    hit(v,'clear')
    assert(hit(v,'close')==app)
    print('PASS '..kind..' keyboard, cancel, submit, late result, clear and return')
end
R.send=original
