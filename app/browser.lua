-- SPDX-License-Identifier: AGPL-3.0-or-later
-- Browser input stays data: never interpolate an address into shell code.
local B={}
local function encode(s)
    return (s:gsub('[^%w%-._~]',function(c)return string.format('%%%02X',c:byte())end))
end
function B.address(input)
    if type(input)~='string' then return nil,'Enter an address or search.' end
    local value=input:match('^%s*(.-)%s*$')
    if #value==0 then return nil,'Enter an address or search.' end
    if #value>4096 or value:find('[%z\1-\31\127]') then return nil,'That address is too long or contains invalid characters.' end
    local scheme=value:match('^([%a][%w+.-]*):')
    if scheme and not value:match('^[^/%s]+:%d+[/]?') then
        scheme=scheme:lower()
        if scheme~='http' and scheme~='https' then return nil,'Use an http or https web address.' end
        value=scheme..value:sub(#scheme+1)
    elseif not value:find('%s') and (value:match('^[^/]+%.[^/]+') or value:match('^localhost[:/]?') or value:match('^%[')) then
        value='https://'..value
    else
        return 'https://duckduckgo.com/?q='..encode(value)
    end
    local authority=value:match('^https?://([^/?#]+)')
    if not authority or authority:find('[%s\\@]') or value:find('\\',1,true) then return nil,'Use a web address without embedded usernames or passwords.' end
    return value
end
function B.open(owner,value)
    local lfs=require('libs/libkoreader-lfs')
    local base=owner.root:match('^(.*)/data$')
    local config=base and io.open(base..'/browser/engine.path','r')
    local image=config and config:read('*l')
    if config then config:close() end
    if not image or image:sub(1,1)~='/' or lfs.attributes(image,'mode')~='file' or lfs.attributes(base..'/browser/run.sh','mode')~='file' then
        return owner:message('The optional browser engine is not installed.')
    end
    local address,err=B.address(value)
    if not address then return owner:message(err)end
    owner:saveProgress()
    if not owner:save() then return end
    local Store=require('storage')
    local temp=owner.root..'/browser-request.tmp'
    local ok,why=Store.writeDurable(temp,address..'\n')
    if ok then ok,why=os.rename(temp,owner.root..'/browser-request')end
    if not ok then os.remove(temp);return owner:message('Could not open browser: '..tostring(why))end
    owner:quit()
end
function B.show(owner)
    owner:input('Web address or search',function(value)B.open(owner,value)end)
end
function B.remote(owner)
    local file=io.open(owner.root..'/remote-browser-url','rb')
    if not file then return owner:message('Start the Mac remote-browser companion and connect the Kindle first.')end
    local address=file:read('*l');file:close()
    if not address or not address:match('^http://127%.0%.0%.1:%d+/#%x+$') then
        return owner:message('The remote browser connection needs to be paired again.')
    end
    B.open(owner,address)
end
return B
