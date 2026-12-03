-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Net/Protobuf/encoder.txt

local string2 = string
local table2 = table
local ipairs2 = ipairs
local assert2 = assert
local pb = require("pb")
local wire_format = require("wire_format")
module("encoder")

function _VarintSize(value)
    if value <= 127 then
        return 1
    end
    if value <= 16383 then
        return 2
    end
    if value <= 2097151 then
        return 3
    end
    if value <= 268435455 then
        return 4
    end
    if value <= 34359738367 then
        return 5
    end
    if value <= 4398046511103 then
        return 6
    end
    if value <= 562949953421311 then
        return 7
    end
    if value <= 72057594037927935 then
        return 8
    end
    return value <= 9223372036854775807 and 9 or 10
end

function _SignedVarintSize(value)
    if value < 0 then
        return 10
    end
    if value <= 127 then
        return 1
    end
    if value <= 16383 then
        return 2
    end
    if value <= 2097151 then
        return 3
    end
    if value <= 268435455 then
        return 4
    end
    if value <= 34359738367 then
        return 5
    end
    if value <= 4398046511103 then
        return 6
    end
    if value <= 562949953421311 then
        return 7
    end
    if value <= 72057594037927935 then
        return 8
    end
    return value <= 9223372036854775807 and 9 or 10
end

function _TagSize(field_number)
    return _VarintSize(wire_format.PackTag(field_number, 0))
end

function _SimpleSizer(compute_value_size)
    return function(field_number, is_repeated, is_packed)
        local tag_size = _TagSize(field_number)
        if is_packed then
            local VarintSize = _VarintSize
            return function(value)
                local result = 0
                for _, element in ipairs2(value) do
                    result = result + compute_value_size(element)
                end
                return result + VarintSize(result) + tag_size
            end
        end
        return is_repeated
            and function(value)
                local result = tag_size * #value
                for _, element in ipairs2(value) do
                    result = result + compute_value_size(element)
                end
                return result
            end
            or function(value)
                return tag_size + compute_value_size(value)
            end
    end
end

function _ModifiedSizer(compute_value_size, modify_value)
    return function(field_number, is_repeated, is_packed)
        local tag_size = _TagSize(field_number)
        if is_packed then
            local VarintSize = _VarintSize
            return function(value)
                local result = 0
                for _, element in ipairs2(value) do
                    result = result + compute_value_size(modify_value(element))
                end
                return result + VarintSize(result) + tag_size
            end
        end
        return is_repeated
            and function(value)
                local result = tag_size * #value
                for _, element in ipairs2(value) do
                    result = result + compute_value_size(modify_value(element))
                end
                return result
            end
            or function(value)
                return tag_size + compute_value_size(modify_value(value))
            end
    end
end

function _FixedSizer(value_size)
    return function(field_number, is_repeated, is_packed)
        local tag_size = _TagSize(field_number)
        local VarintSize
        if is_packed then
            VarintSize = _VarintSize
            return function(value)
                local result = #value * value_size
                return result + VarintSize(result) + tag_size
            end
        end
        if is_repeated then
            VarintSize = value_size + tag_size
            return function(value)
                return #value * VarintSize
            end
        end
        VarintSize = value_size + tag_size
        return function(value)
            return VarintSize
        end
    end
end

Int32Sizer = _SimpleSizer(_SignedVarintSize)
Int64Sizer = Int32Sizer
EnumSizer = Int32Sizer
UInt32Sizer = _SimpleSizer(_VarintSize)
UInt64Sizer = UInt32Sizer
SInt32Sizer = _ModifiedSizer(_SignedVarintSize, wire_format.ZigZagEncode)
SInt64Sizer = SInt32Sizer
Fixed32Sizer = _FixedSizer(4)
SFixed32Sizer = Fixed32Sizer
FloatSizer = Fixed32Sizer
Fixed64Sizer = _FixedSizer(8)
SFixed64Sizer = Fixed64Sizer
DoubleSizer = Fixed64Sizer
BoolSizer = _FixedSizer(1)

function StringSizer(field_number, is_repeated, is_packed)
    local tag_size = _TagSize(field_number)
    local VarintSize = _VarintSize
    assert2(not is_packed)
    return is_repeated
        and function(value)
            local result = tag_size * #value
            for _, element in ipairs2(value) do
                local l = #element
                result = result + VarintSize(l) + l
            end
            return result
        end
        or function(value)
            local l = #value
            return tag_size + VarintSize(l) + l
        end
end

function BytesSizer(field_number, is_repeated, is_packed)
    local tag_size = _TagSize(field_number)
    local VarintSize = _VarintSize
    assert2(not is_packed)
    return is_repeated
        and function(value)
            local result = tag_size * #value
            for _, element in ipairs2(value) do
                local l = #element
                result = result + VarintSize(l) + l
            end
            return result
        end
        or function(value)
            local l = #value
            return tag_size + VarintSize(l) + l
        end
end

function MessageSizer(field_number, is_repeated, is_packed)
    local tag_size = _TagSize(field_number)
    local VarintSize = _VarintSize
    assert2(not is_packed)
    return is_repeated
        and function(value)
            local result = tag_size * #value
            for _, element in ipairs2(value) do
                local l = element:ByteSize()
                result = result + VarintSize(l) + l
            end
            return result
        end
        or function(value)
            local l = value:ByteSize()
            return tag_size + VarintSize(l) + l
        end
end

local _EncodeVarint = pb.varint_encoder
local _EncodeSignedVarint = pb.signed_varint_encoder

function _VarintBytes(value)
    local out = {}

    local function write(value)
        out[#out + 1] = value
    end

    _EncodeSignedVarint(write, value)
    return table2.concat(out)
end

function TagBytes(field_number, wire_type)
    return _VarintBytes(wire_format.PackTag(field_number, wire_type))
end

function _SimpleEncoder(wire_type, encode_value, compute_value_size)
    return function(field_number, is_repeated, is_packed)
        local tag_bytes
        if is_packed then
            tag_bytes = TagBytes(field_number, wire_format.WIRETYPE_LENGTH_DELIMITED)
            local EncodeVarint = _EncodeVarint
            return function(write, value)
                write(tag_bytes)
                local size = 0
                for _, element in ipairs2(value) do
                    size = size + compute_value_size(element)
                end
                EncodeVarint(write, size)
                for element in value do
                    encode_value(write, element)
                end
            end
        end
        if is_repeated then
            tag_bytes = TagBytes(field_number, wire_type)
            return function(write, value)
                for _, element in ipairs2(value) do
                    write(tag_bytes)
                    encode_value(write, element)
                end
            end
        end
        tag_bytes = TagBytes(field_number, wire_type)
        return function(write, value)
            write(tag_bytes)
            encode_value(write, value)
        end
    end
end

function _ModifiedEncoder(wire_type, encode_value, compute_value_size, modify_value)
    return function(field_number, is_repeated, is_packed)
        local tag_bytes
        if is_packed then
            tag_bytes = TagBytes(field_number, wire_format.WIRETYPE_LENGTH_DELIMITED)
            local EncodeVarint = _EncodeVarint
            return function(write, value)
                write(tag_bytes)
                local size = 0
                for _, element in ipairs2(value) do
                    size = size + compute_value_size(modify_value(element))
                end
                EncodeVarint(write, size)
                for _, element in ipairs2(value) do
                    encode_value(write, modify_value(element))
                end
            end
        end
        if is_repeated then
            tag_bytes = TagBytes(field_number, wire_type)
            return function(write, value)
                for _, element in ipairs2(value) do
                    write(tag_bytes)
                    encode_value(write, modify_value(element))
                end
            end
        end
        tag_bytes = TagBytes(field_number, wire_type)
        return function(write, value)
            write(tag_bytes)
            encode_value(write, modify_value(value))
        end
    end
end

function _StructPackEncoder(wire_type, value_size, format)
    return function(field_number, is_repeated, is_packed)
        local struct_pack = pb.struct_pack
        local tag_bytes
        if is_packed then
            tag_bytes = TagBytes(field_number, wire_format.WIRETYPE_LENGTH_DELIMITED)
            local EncodeVarint = _EncodeVarint
            return function(write, value)
                write(tag_bytes)
                EncodeVarint(write, #value * value_size)
                for _, element in ipairs2(value) do
                    struct_pack(write, format, element)
                end
            end
        end
        if is_repeated then
            tag_bytes = TagBytes(field_number, wire_type)
            return function(write, value)
                for _, element in ipairs2(value) do
                    write(tag_bytes)
                    struct_pack(write, format, element)
                end
            end
        end
        tag_bytes = TagBytes(field_number, wire_type)
        return function(write, value)
            write(tag_bytes)
            struct_pack(write, format, value)
        end
    end
end

Int32Encoder = _SimpleEncoder(wire_format.WIRETYPE_VARINT, _EncodeSignedVarint, _SignedVarintSize)
Int64Encoder = Int32Encoder
EnumEncoder = Int32Encoder
UInt32Encoder = _SimpleEncoder(wire_format.WIRETYPE_VARINT, _EncodeVarint, _VarintSize)
UInt64Encoder = UInt32Encoder
SInt32Encoder = _ModifiedEncoder(wire_format.WIRETYPE_VARINT, _EncodeVarint, _VarintSize,
    wire_format.ZigZagEncode32)
SInt64Encoder = _ModifiedEncoder(wire_format.WIRETYPE_VARINT, _EncodeVarint, _VarintSize,
    wire_format.ZigZagEncode64)
Fixed32Encoder = _StructPackEncoder(wire_format.WIRETYPE_FIXED32, 4, string2.byte("I"))
Fixed64Encoder = _StructPackEncoder(wire_format.WIRETYPE_FIXED64, 8, string2.byte("Q"))
SFixed32Encoder = _StructPackEncoder(wire_format.WIRETYPE_FIXED32, 4, string2.byte("i"))
SFixed64Encoder = _StructPackEncoder(wire_format.WIRETYPE_FIXED64, 8, string2.byte("q"))
FloatEncoder = _StructPackEncoder(wire_format.WIRETYPE_FIXED32, 4, string2.byte("f"))
DoubleEncoder = _StructPackEncoder(wire_format.WIRETYPE_FIXED64, 8, string2.byte("d"))

function BoolEncoder(field_number, is_repeated, is_packed)
    local false_byte = "\000"
    local true_byte = "\001"
    local tag_bytes
    if is_packed then
        tag_bytes = TagBytes(field_number, wire_format.WIRETYPE_LENGTH_DELIMITED)
        local EncodeVarint = _EncodeVarint
        return function(write, value)
            write(tag_bytes)
            EncodeVarint(write, #value)
            for _, element in ipairs2(value) do
                if element then
                    write(true_byte)
                else
                    write(false_byte)
                end
            end
        end
    end
    if is_repeated then
        tag_bytes = TagBytes(field_number, wire_format.WIRETYPE_VARINT)
        return function(write, value)
            for _, element in ipairs2(value) do
                write(tag_bytes)
                if element then
                    write(true_byte)
                else
                    write(false_byte)
                end
            end
        end
    end
    tag_bytes = TagBytes(field_number, wire_format.WIRETYPE_VARINT)
    return function(write, value)
        write(tag_bytes)
        if value then
            return write(true_byte)
        else
            return write(false_byte)
        end
    end
end

function StringEncoder(field_number, is_repeated, is_packed)
    local tag = TagBytes(field_number, wire_format.WIRETYPE_LENGTH_DELIMITED)
    local EncodeVarint = _EncodeVarint
    assert2(not is_packed)
    return is_repeated
        and function(write, value)
            for _, element in ipairs2(value) do
                write(tag)
                EncodeVarint(write, #element)
                write(element)
            end
        end
        or function(write, value)
            write(tag)
            EncodeVarint(write, #value)
            return write(value)
        end
end

function BytesEncoder(field_number, is_repeated, is_packed)
    local tag = TagBytes(field_number, wire_format.WIRETYPE_LENGTH_DELIMITED)
    local EncodeVarint = _EncodeVarint
    assert2(not is_packed)
    return is_repeated
        and function(write, value)
            for _, element in ipairs2(value) do
                write(tag)
                EncodeVarint(write, #element)
                write(element)
            end
        end
        or function(write, value)
            write(tag)
            EncodeVarint(write, #value)
            return write(value)
        end
end

function MessageEncoder(field_number, is_repeated, is_packed)
    local tag = TagBytes(field_number, wire_format.WIRETYPE_LENGTH_DELIMITED)
    local EncodeVarint = _EncodeVarint
    assert2(not is_packed)
    return is_repeated
        and function(write, value)
            for _, element in ipairs2(value) do
                write(tag)
                EncodeVarint(write, element:ByteSize())
                element:_InternalSerialize(write)
            end
        end
        or function(write, value)
            write(tag)
            EncodeVarint(write, value:ByteSize())
            return value:_InternalSerialize(write)
        end
end
