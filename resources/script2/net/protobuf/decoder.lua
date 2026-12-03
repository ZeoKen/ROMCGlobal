-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Net/Protobuf/decoder.txt

local string2 = string
local table2 = table
local assert2 = assert
local ipairs2 = ipairs
local error2 = error
local print2 = print
local LogUtility2 = LogUtility
local ProtobufPool2 = ProtobufPool
local ProtobufPool_Get = ProtobufPool2.Get
local pb = require("pb")
local encoder = require("encoder")
local wire_format = require("wire_format")
module("decoder")
local _DecodeVarint = pb.varint_decoder
local _DecodeSignedVarint = pb.signed_varint_decoder
local _DecodeVarint32 = pb.varint_decoder
local _DecodeSignedVarint32 = pb.signed_varint_decoder
ReadTag = pb.read_tag

local function _SimpleDecoder(wire_type, decode_value)
    return function(field_number, is_repeated, is_packed, key, new_default)
        local DecodeVarint
        if is_packed then
            DecodeVarint = _DecodeVarint
            return function(buffer, pos, pend, message, field_dict)
                local value = field_dict[key]
                if value == nil then
                    value = new_default(message)
                    field_dict[key] = value
                end
                local endpoint = nil
                local result, result2 = DecodeVarint(buffer, pos)
                pos = result2
                endpoint = result + pos
                if pend < endpoint then
                    error2("Truncated message.")
                end
                local element = nil
                while pos < endpoint do
                    element, pos = decode_value(buffer, pos)
                    value[#value + 1] = element
                end
                if endpoint < pos then
                    value:remove(#value)
                    error2("Packed element was truncated.")
                end
                return pos
            end
        end
        if is_repeated then
            local tag_len, sub
            DecodeVarint = encoder.TagBytes(field_number, wire_type)
            tag_len = #DecodeVarint
            sub = string2.sub
            return function(buffer, pos, pend, message, field_dict)
                local value = field_dict[key]
                if value == nil then
                    value = new_default(message)
                    field_dict[key] = value
                end
                local new_pos
                repeat
                    local element
                    element, new_pos = decode_value(buffer, pos)
                    value:append(element)
                    pos = new_pos + tag_len
                    if sub(buffer, new_pos + 1, pos) ~= DecodeVarint then
                        break
                    end
                until pend <= new_pos
                if pend < new_pos then
                    error2("Truncated message.")
                end
                return new_pos
            end
        else
            return function(buffer, pos, pend, message, field_dict)
                local value = key
                local result, result2 = decode_value(buffer, pos)
                pos = result2
                field_dict[value] = result
                if pend < pos then
                    field_dict[key] = nil
                    error2("Truncated message.")
                end
                return pos
            end
        end
    end
end

local function _ModifiedDecoder(wire_type, decode_value, modify_value)
    local function InnerDecode(buffer, pos)
        local result, new_pos = decode_value(buffer, pos)
        return modify_value(result), new_pos
    end

    return _SimpleDecoder(wire_type, InnerDecode)
end

local function _StructPackDecoder(wire_type, value_size, format)
    local struct_unpack = pb.struct_unpack

    function InnerDecode(buffer, pos)
        local new_pos = pos + value_size
        local result = struct_unpack(format, buffer, pos)
        return result, new_pos
    end

    return _SimpleDecoder(wire_type, InnerDecode)
end

local function _Boolean(value)
    return value ~= 0
end

Int32Decoder = _SimpleDecoder(wire_format.WIRETYPE_VARINT, _DecodeSignedVarint32)
EnumDecoder = Int32Decoder
Int64Decoder = _SimpleDecoder(wire_format.WIRETYPE_VARINT, _DecodeSignedVarint)
UInt32Decoder = _SimpleDecoder(wire_format.WIRETYPE_VARINT, _DecodeVarint32)
UInt64Decoder = _SimpleDecoder(wire_format.WIRETYPE_VARINT, _DecodeVarint)
SInt32Decoder = _ModifiedDecoder(wire_format.WIRETYPE_VARINT, _DecodeVarint32,
    wire_format.ZigZagDecode32)
SInt64Decoder = _ModifiedDecoder(wire_format.WIRETYPE_VARINT, _DecodeVarint,
    wire_format.ZigZagDecode64)
Fixed32Decoder = _StructPackDecoder(wire_format.WIRETYPE_FIXED32, 4, string2.byte("I"))
Fixed64Decoder = _StructPackDecoder(wire_format.WIRETYPE_FIXED64, 8, string2.byte("Q"))
SFixed32Decoder = _StructPackDecoder(wire_format.WIRETYPE_FIXED32, 4, string2.byte("i"))
SFixed64Decoder = _StructPackDecoder(wire_format.WIRETYPE_FIXED64, 8, string2.byte("q"))
FloatDecoder = _StructPackDecoder(wire_format.WIRETYPE_FIXED32, 4, string2.byte("f"))
DoubleDecoder = _StructPackDecoder(wire_format.WIRETYPE_FIXED64, 8, string2.byte("d"))
BoolDecoder = _ModifiedDecoder(wire_format.WIRETYPE_VARINT, _DecodeVarint, _Boolean)

function StringDecoder(field_number, is_repeated, is_packed, key, new_default)
    local DecodeVarint = _DecodeVarint
    local sub = string2.sub
    assert2(not is_packed)
    if is_repeated then
        local tag_bytes = encoder.TagBytes(field_number, wire_format.WIRETYPE_LENGTH_DELIMITED)
        local tag_len = #tag_bytes
        return function(buffer, pos, pend, message, field_dict)
            local value = field_dict[key]
            if value == nil then
                value = new_default(message)
                field_dict[key] = value
            end
            local new_pos
            repeat
                local size
                size, new_pos = nil
                size, pos = DecodeVarint(buffer, pos)
                new_pos = pos + size
                if pend < new_pos then
                    error2("Truncated string.")
                end
                value:append(sub(buffer, pos + 1, new_pos))
                pos = new_pos + tag_len
            until sub(buffer, new_pos + 1, pos) ~= tag_bytes or new_pos == pend
            return new_pos
        end
    else
        return function(buffer, pos, pend, message, field_dict)
            local size, new_pos = nil
            size, pos = DecodeVarint(buffer, pos)
            new_pos = pos + size
            if pend < new_pos then
                error2("Truncated string.")
            end
            field_dict[key] = sub(buffer, pos + 1, new_pos)
            return new_pos
        end
    end
end

function BytesDecoder(field_number, is_repeated, is_packed, key, new_default)
    local DecodeVarint = _DecodeVarint
    local sub = string2.sub
    assert2(not is_packed)
    if is_repeated then
        local tag_bytes = encoder.TagBytes(field_number, wire_format.WIRETYPE_LENGTH_DELIMITED)
        local tag_len = #tag_bytes
        return function(buffer, pos, pend, message, field_dict)
            local value = field_dict[key]
            if value == nil then
                value = new_default(message)
                field_dict[key] = value
            end
            local new_pos
            repeat
                local size
                size, new_pos = nil
                size, pos = DecodeVarint(buffer, pos)
                new_pos = pos + size
                if pend < new_pos then
                    error2("Truncated string.")
                end
                value:append(sub(buffer, pos + 1, new_pos))
                pos = new_pos + tag_len
            until sub(buffer, new_pos + 1, pos) ~= tag_bytes or new_pos == pend
            return new_pos
        end
    else
        return function(buffer, pos, pend, message, field_dict)
            local size, new_pos = nil
            size, pos = DecodeVarint(buffer, pos)
            new_pos = pos + size
            if pend < new_pos then
                error2("Truncated string.")
            end
            field_dict[key] = sub(buffer, pos + 1, new_pos)
            return new_pos
        end
    end
end

function MessageDecoder(field_number, is_repeated, is_packed, key, new_default)
    local DecodeVarint = _DecodeVarint
    local sub = string2.sub
    assert2(not is_packed)
    if is_repeated then
        local tag_bytes = encoder.TagBytes(field_number, wire_format.WIRETYPE_LENGTH_DELIMITED)
        local tag_len = #tag_bytes
        return function(buffer, pos, pend, message, field_dict)
            local value = field_dict[key]
            if value == nil then
                value = new_default(message)
                field_dict[key] = value
            end
            local new_pos
            repeat
                local size
                size, new_pos = nil
                size, pos = DecodeVarint(buffer, pos)
                new_pos = pos + size
                if pend < new_pos then
                    error2("Truncated message.")
                end
                if value:add():_InternalParse(buffer, pos, new_pos) ~= new_pos then
                    error2("Unexpected end-group tag.")
                end
                pos = new_pos + tag_len
            until sub(buffer, new_pos + 1, pos) ~= tag_bytes or new_pos == pend
            return new_pos
        end
    else
        return function(buffer, pos, pend, message, field_dict)
            local value = field_dict[key]
            if value == nil then
                value = new_default(message)
                field_dict[key] = value
            end
            local size, new_pos = nil
            size, pos = DecodeVarint(buffer, pos)
            new_pos = pos + size
            if pend < new_pos then
                error2("Truncated message.")
            end
            if value:_InternalParse(buffer, pos, new_pos) ~= new_pos then
                error2("Unexpected end-group tag.")
            end
            return new_pos
        end
    end
end

function _SkipVarint(buffer, pos, pend, descriptorName)
    local value = nil
    local result, result2 = _DecodeVarint(buffer, pos)
    pos = result2
    return pos
end

function _SkipFixed64(buffer, pos, pend, descriptorName)
    pos = pos + 8
    if pend < pos then
        error2("Truncated message." .. descriptorName)
    end
    return pos
end

function _SkipLengthDelimited(buffer, pos, pend, descriptorName)
    local size = nil
    size, pos = _DecodeVarint(buffer, pos)
    pos = pos + size
    if pend < pos then
        error2("Truncated message." .. descriptorName)
    end
    return pos
end

function _SkipFixed32(buffer, pos, pend, descriptorName)
    pos = pos + 4
    if pend < pos then
        error2("Truncated message." .. descriptorName)
    end
    return pos
end

function _RaiseInvalidWireType(buffer, pos, pend, descriptorName)
    error2("Tag had invalid wire type." .. descriptorName)
end

function _FieldSkipper()
    WIRETYPE_TO_SKIPPER = {
        _SkipVarint, _SkipFixed64, _SkipLengthDelimited, _SkipGroup, _EndGroup, _SkipFixed32,
        _RaiseInvalidWireType, _RaiseInvalidWireType
    }
    local ord = string2.byte
    local sub = string2.sub
    return function(buffer, pos, pend, tag_bytes, descriptorName)
        local wire_type = ord(sub(tag_bytes, 1, 1)) % 8 + 1
        return WIRETYPE_TO_SKIPPER[wire_type](buffer, pos, pend, descriptorName)
    end
end

SkipField = _FieldSkipper()
