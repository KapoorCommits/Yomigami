local B=require('browser')
assert(B.address('  example.com/article  ')=='https://example.com/article')
assert(B.address('https://example.com/?q=one&two=3')=='https://example.com/?q=one&two=3')
assert(B.address('HTTP://example.com')=='http://example.com')
assert(B.address('example.com:8443/path')=='https://example.com:8443/path')
assert(B.address('https://[::1]:8443/')=='https://[::1]:8443/')
assert(B.address('a book & manga')=='https://duckduckgo.com/?q=a%20book%20%26%20manga')
for _,v in ipairs({'','javascript:alert(1)','file:///etc/passwd','data:text/html,test','https://user:password@example.com','https://example.com\ncommand','https://example.com\\evil',string.rep('x',4097)})do assert(not B.address(v),v)end
local literal="https://example.com/?q=$(touch%20/tmp/no)&title='quoted'"
assert(B.address(literal)==literal) -- The launcher must pass this as one argument, never evaluate it.
print('PASS browser address handling: schemes, search encoding, credentials, control characters and literal shell punctuation')
