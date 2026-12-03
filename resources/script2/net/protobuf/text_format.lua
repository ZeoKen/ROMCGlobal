-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Net/Protobuf/text_format.txt

local string2 = string
local math2 = math
local print2 = print
local getmetatable2 = getmetatable
local table2 = table
local ipairs2 = ipairs
local tostring2 = tostring
autoImport("descriptor")
local descriptor2 = descriptor
module("text_format")

function format(buffer)
    local len = string2.len(buffer)
    for i = 1, len, 16 do
        local text = ""
        for j = i, math2.min(i + 16 - 1, len) do
            text = string2.format("%s  %02x", text, string2.byte(buffer, j))
        end
    end
end

local FieldDescriptor = descriptor2.FieldDescriptor

function msg_format_indent(write, msg, indent)
    for field, value in msg:ListFields() do
        local function print_field(field_value)
            local name = field.name
            write(string2.rep(" ", indent))
            if field.type == FieldDescriptor.TYPE_MESSAGE then
                local extensions = getmetatable2(msg)._extensions_by_name
                if extensions[field.full_name] then
                    write("[" .. name
                        .. [[] {
]])
                else
                    write(name
                        .. [[ {
]])
                end
                msg_format_indent(write, field_value, indent + 4)
                write(string2.rep(" ", indent))
                write([[}
]])
            else
                write(string2.format([[%s: %s
]],
                    name, tostring2(field_value)))
            end
        end

        if field.label == FieldDescriptor.LABEL_REPEATED then
            for _, k in ipairs2(value) do
                print_field(k)
            end
        else
            print_field(value)
        end
    end
end

function msg_format(msg)
    local out = {}

    local function write(value)
        out[#out + 1] = value
    end

    msg_format_indent(write, msg, 0)
    return table2.concat(out)
end
