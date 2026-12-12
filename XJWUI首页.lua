--[[
    __  __        _    __        __
    \ \/ /       | |   \ \      / /
     \  /     _  | |    \ \ /\ / / 
     /  \    | |_| |     \ V  V /  
    /_/\_\    \___/       \_/\_/   
]]

return function(Library, Window)
    assert(type(Library) == "table", "Library 不能为空")
    assert(type(Window) == "table", "Window 不能为空")

pcall(function()
    Library:BuildHelioHome(Window)
end)
end
