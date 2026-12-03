-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Net/Protobuf/protobuf.txt

local setmetatable2 = setmetatable
local rawset2 = rawset
local rawget2 = rawget
local error2 = error
local assert2 = assert
local ipairs2 = ipairs
local pairs2 = pairs
local print2 = print
local table2 = table
local string2 = string
local tostring2 = tostring
local type2 = type
local LogUtility2 = LogUtility
local pb = require("pb")
autoImport("ProtobufPool")
autoImport("text_format")
autoImport("wire_format")
autoImport("type_checkers")
autoImport("encoder")
autoImport("decoder")
autoImport("listener")
autoImport("containers")
autoImport("descriptor")
autoImport("TableUtil")
local ProtobufPool2 = ProtobufPool
local ProtobufPool_Get = ProtobufPool2.Get
local ProtobufPool_Add = ProtobufPool2.Add
local text_format2 = text_format
local wire_format2 = wire_format
local type_checkers2 = type_checkers
local encoder2 = encoder
local decoder2 = decoder
local listener_mod = listener
local containers2 = containers
local descriptor2 = descriptor
local FieldDescriptor = descriptor2.FieldDescriptor
local MessageType = FieldDescriptor.TYPE_MESSAGE
module("protobuf")

local function make_descriptor(name, descriptor, usable_key)
    local meta = {
        __newindex = function(self, key, value)
            if usable_key[key] then
                rawset2(self, key, value)
            else
                error2("error key: " .. key)
            end
        end
    }
    meta.__index = meta

    function meta.__call()
        return setmetatable2({}, meta)
    end

    _M[name] = setmetatable2(descriptor, meta)
end

make_descriptor("Descriptor", {},
    {
        name = true,
        full_name = true,
        filename = true,
        containing_type = true,
        fields = true,
        nested_types = true,
        enum_types = true,
        extensions = true,
        options = true,
        is_extendable = true,
        extension_ranges = true
    })
make_descriptor("FieldDescriptor", FieldDescriptor,
    {
        name = true,
        full_name = true,
        index = true,
        number = true,
        type = true,
        cpp_type = true,
        label = true,
        has_default_value = true,
        default_value = true,
        containing_type = true,
        message_type = true,
        enum_type = true,
        is_extension = true,
        extension_scope = true
    })
make_descriptor("EnumDescriptor", {},
    { name = true, full_name = true, values = true, containing_type = true, options = true })
make_descriptor("EnumValueDescriptor", {},
    { name = true, index = true, number = true, type = true, options = true })
local FIELD_TYPE_TO_WIRE_TYPE = {
    [FieldDescriptor.TYPE_DOUBLE] = wire_format2.WIRETYPE_FIXED64,
    [FieldDescriptor.TYPE_FLOAT] = wire_format2.WIRETYPE_FIXED32,
    [FieldDescriptor.TYPE_INT64] = wire_format2.WIRETYPE_VARINT,
    [FieldDescriptor.TYPE_UINT64] = wire_format2.WIRETYPE_VARINT,
    [FieldDescriptor.TYPE_INT32] = wire_format2.WIRETYPE_VARINT,
    [FieldDescriptor.TYPE_FIXED64] = wire_format2.WIRETYPE_FIXED64,
    [FieldDescriptor.TYPE_FIXED32] = wire_format2.WIRETYPE_FIXED32,
    [FieldDescriptor.TYPE_BOOL] = wire_format2.WIRETYPE_VARINT,
    [FieldDescriptor.TYPE_STRING] = wire_format2.WIRETYPE_LENGTH_DELIMITED,
    [FieldDescriptor.TYPE_GROUP] = wire_format2.WIRETYPE_START_GROUP,
    [FieldDescriptor.TYPE_MESSAGE] = wire_format2.WIRETYPE_LENGTH_DELIMITED,
    [FieldDescriptor.TYPE_BYTES] = wire_format2.WIRETYPE_LENGTH_DELIMITED,
    [FieldDescriptor.TYPE_UINT32] = wire_format2.WIRETYPE_VARINT,
    [FieldDescriptor.TYPE_ENUM] = wire_format2.WIRETYPE_VARINT,
    [FieldDescriptor.TYPE_SFIXED32] = wire_format2.WIRETYPE_FIXED32,
    [FieldDescriptor.TYPE_SFIXED64] = wire_format2.WIRETYPE_FIXED64,
    [FieldDescriptor.TYPE_SINT32] = wire_format2.WIRETYPE_VARINT,
    [FieldDescriptor.TYPE_SINT64] = wire_format2.WIRETYPE_VARINT
}
local NON_PACKABLE_TYPES = {
    [FieldDescriptor.TYPE_STRING] = true,
    [FieldDescriptor.TYPE_GROUP] = true,
    [FieldDescriptor.TYPE_MESSAGE] = true,
    [FieldDescriptor.TYPE_BYTES] = true
}
local _VALUE_CHECKERS = {
    [FieldDescriptor.CPPTYPE_INT32] = type_checkers2.Int32ValueChecker(),
    [FieldDescriptor.CPPTYPE_INT64] = type_checkers2.Int64ValueChecker(),
    [FieldDescriptor.CPPTYPE_UINT32] = type_checkers2.Uint32ValueChecker(),
    [FieldDescriptor.CPPTYPE_UINT64] = type_checkers2.Uint64ValueChecker(),
    [FieldDescriptor.CPPTYPE_DOUBLE] = type_checkers2.TypeChecker({ number = true }),
    [FieldDescriptor.CPPTYPE_FLOAT] = type_checkers2.TypeChecker({ number = true }),
    [FieldDescriptor.CPPTYPE_BOOL] = type_checkers2.TypeChecker({
        boolean = true,
        bool = true,
        int = true
    }),
    [FieldDescriptor.CPPTYPE_ENUM] = type_checkers2.Int32ValueChecker(),
    [FieldDescriptor.CPPTYPE_STRING] = type_checkers2.TypeChecker({ string = true })
}
local TYPE_TO_BYTE_SIZE_FN = {
    [FieldDescriptor.TYPE_DOUBLE] = wire_format2.DoubleByteSize,
    [FieldDescriptor.TYPE_FLOAT] = wire_format2.FloatByteSize,
    [FieldDescriptor.TYPE_INT64] = wire_format2.Int64ByteSize,
    [FieldDescriptor.TYPE_UINT64] = wire_format2.UInt64ByteSize,
    [FieldDescriptor.TYPE_INT32] = wire_format2.Int32ByteSize,
    [FieldDescriptor.TYPE_FIXED64] = wire_format2.Fixed64ByteSize,
    [FieldDescriptor.TYPE_FIXED32] = wire_format2.Fixed32ByteSize,
    [FieldDescriptor.TYPE_BOOL] = wire_format2.BoolByteSize,
    [FieldDescriptor.TYPE_STRING] = wire_format2.StringByteSize,
    [FieldDescriptor.TYPE_GROUP] = wire_format2.GroupByteSize,
    [FieldDescriptor.TYPE_MESSAGE] = wire_format2.MessageByteSize,
    [FieldDescriptor.TYPE_BYTES] = wire_format2.BytesByteSize,
    [FieldDescriptor.TYPE_UINT32] = wire_format2.UInt32ByteSize,
    [FieldDescriptor.TYPE_ENUM] = wire_format2.EnumByteSize,
    [FieldDescriptor.TYPE_SFIXED32] = wire_format2.SFixed32ByteSize,
    [FieldDescriptor.TYPE_SFIXED64] = wire_format2.SFixed64ByteSize,
    [FieldDescriptor.TYPE_SINT32] = wire_format2.SInt32ByteSize,
    [FieldDescriptor.TYPE_SINT64] = wire_format2.SInt64ByteSize
}
local TYPE_TO_ENCODER = {
    [FieldDescriptor.TYPE_DOUBLE] = encoder2.DoubleEncoder,
    [FieldDescriptor.TYPE_FLOAT] = encoder2.FloatEncoder,
    [FieldDescriptor.TYPE_INT64] = encoder2.Int64Encoder,
    [FieldDescriptor.TYPE_UINT64] = encoder2.UInt64Encoder,
    [FieldDescriptor.TYPE_INT32] = encoder2.Int32Encoder,
    [FieldDescriptor.TYPE_FIXED64] = encoder2.Fixed64Encoder,
    [FieldDescriptor.TYPE_FIXED32] = encoder2.Fixed32Encoder,
    [FieldDescriptor.TYPE_BOOL] = encoder2.BoolEncoder,
    [FieldDescriptor.TYPE_STRING] = encoder2.StringEncoder,
    [FieldDescriptor.TYPE_GROUP] = encoder2.GroupEncoder,
    [FieldDescriptor.TYPE_MESSAGE] = encoder2.MessageEncoder,
    [FieldDescriptor.TYPE_BYTES] = encoder2.BytesEncoder,
    [FieldDescriptor.TYPE_UINT32] = encoder2.UInt32Encoder,
    [FieldDescriptor.TYPE_ENUM] = encoder2.EnumEncoder,
    [FieldDescriptor.TYPE_SFIXED32] = encoder2.SFixed32Encoder,
    [FieldDescriptor.TYPE_SFIXED64] = encoder2.SFixed64Encoder,
    [FieldDescriptor.TYPE_SINT32] = encoder2.SInt32Encoder,
    [FieldDescriptor.TYPE_SINT64] = encoder2.SInt64Encoder
}
local TYPE_TO_SIZER = {
    [FieldDescriptor.TYPE_DOUBLE] = encoder2.DoubleSizer,
    [FieldDescriptor.TYPE_FLOAT] = encoder2.FloatSizer,
    [FieldDescriptor.TYPE_INT64] = encoder2.Int64Sizer,
    [FieldDescriptor.TYPE_UINT64] = encoder2.UInt64Sizer,
    [FieldDescriptor.TYPE_INT32] = encoder2.Int32Sizer,
    [FieldDescriptor.TYPE_FIXED64] = encoder2.Fixed64Sizer,
    [FieldDescriptor.TYPE_FIXED32] = encoder2.Fixed32Sizer,
    [FieldDescriptor.TYPE_BOOL] = encoder2.BoolSizer,
    [FieldDescriptor.TYPE_STRING] = encoder2.StringSizer,
    [FieldDescriptor.TYPE_GROUP] = encoder2.GroupSizer,
    [FieldDescriptor.TYPE_MESSAGE] = encoder2.MessageSizer,
    [FieldDescriptor.TYPE_BYTES] = encoder2.BytesSizer,
    [FieldDescriptor.TYPE_UINT32] = encoder2.UInt32Sizer,
    [FieldDescriptor.TYPE_ENUM] = encoder2.EnumSizer,
    [FieldDescriptor.TYPE_SFIXED32] = encoder2.SFixed32Sizer,
    [FieldDescriptor.TYPE_SFIXED64] = encoder2.SFixed64Sizer,
    [FieldDescriptor.TYPE_SINT32] = encoder2.SInt32Sizer,
    [FieldDescriptor.TYPE_SINT64] = encoder2.SInt64Sizer
}
local TYPE_TO_DECODER = {
    [FieldDescriptor.TYPE_DOUBLE] = decoder2.DoubleDecoder,
    [FieldDescriptor.TYPE_FLOAT] = decoder2.FloatDecoder,
    [FieldDescriptor.TYPE_INT64] = decoder2.Int64Decoder,
    [FieldDescriptor.TYPE_UINT64] = decoder2.UInt64Decoder,
    [FieldDescriptor.TYPE_INT32] = decoder2.Int32Decoder,
    [FieldDescriptor.TYPE_FIXED64] = decoder2.Fixed64Decoder,
    [FieldDescriptor.TYPE_FIXED32] = decoder2.Fixed32Decoder,
    [FieldDescriptor.TYPE_BOOL] = decoder2.BoolDecoder,
    [FieldDescriptor.TYPE_STRING] = decoder2.StringDecoder,
    [FieldDescriptor.TYPE_GROUP] = decoder2.GroupDecoder,
    [FieldDescriptor.TYPE_MESSAGE] = decoder2.MessageDecoder,
    [FieldDescriptor.TYPE_BYTES] = decoder2.BytesDecoder,
    [FieldDescriptor.TYPE_UINT32] = decoder2.UInt32Decoder,
    [FieldDescriptor.TYPE_ENUM] = decoder2.EnumDecoder,
    [FieldDescriptor.TYPE_SFIXED32] = decoder2.SFixed32Decoder,
    [FieldDescriptor.TYPE_SFIXED64] = decoder2.SFixed64Decoder,
    [FieldDescriptor.TYPE_SINT32] = decoder2.SInt32Decoder,
    [FieldDescriptor.TYPE_SINT64] = decoder2.SInt64Decoder
}
local FIELD_TYPE_TO_WIRE_TYPE2 = {
    [FieldDescriptor.TYPE_DOUBLE] = wire_format2.WIRETYPE_FIXED64,
    [FieldDescriptor.TYPE_FLOAT] = wire_format2.WIRETYPE_FIXED32,
    [FieldDescriptor.TYPE_INT64] = wire_format2.WIRETYPE_VARINT,
    [FieldDescriptor.TYPE_UINT64] = wire_format2.WIRETYPE_VARINT,
    [FieldDescriptor.TYPE_INT32] = wire_format2.WIRETYPE_VARINT,
    [FieldDescriptor.TYPE_FIXED64] = wire_format2.WIRETYPE_FIXED64,
    [FieldDescriptor.TYPE_FIXED32] = wire_format2.WIRETYPE_FIXED32,
    [FieldDescriptor.TYPE_BOOL] = wire_format2.WIRETYPE_VARINT,
    [FieldDescriptor.TYPE_STRING] = wire_format2.WIRETYPE_LENGTH_DELIMITED,
    [FieldDescriptor.TYPE_GROUP] = wire_format2.WIRETYPE_START_GROUP,
    [FieldDescriptor.TYPE_MESSAGE] = wire_format2.WIRETYPE_LENGTH_DELIMITED,
    [FieldDescriptor.TYPE_BYTES] = wire_format2.WIRETYPE_LENGTH_DELIMITED,
    [FieldDescriptor.TYPE_UINT32] = wire_format2.WIRETYPE_VARINT,
    [FieldDescriptor.TYPE_ENUM] = wire_format2.WIRETYPE_VARINT,
    [FieldDescriptor.TYPE_SFIXED32] = wire_format2.WIRETYPE_FIXED32,
    [FieldDescriptor.TYPE_SFIXED64] = wire_format2.WIRETYPE_FIXED64,
    [FieldDescriptor.TYPE_SINT32] = wire_format2.WIRETYPE_VARINT,
    [FieldDescriptor.TYPE_SINT64] = wire_format2.WIRETYPE_VARINT
}

local function IsTypePackable(field_type)
    return NON_PACKABLE_TYPES[field_type] == nil
end

local function GetTypeChecker(cpp_type, field_type)
    if cpp_type ~= FieldDescriptor.CPPTYPE_STRING or field_type ~= FieldDescriptor.TYPE_STRING then
        return _VALUE_CHECKERS[cpp_type]
    else
        return type_checkers2.UnicodeValueChecker()
    end
end

local function _DefaultValueConstructorForField(field)
    local message_type
    if field.label == FieldDescriptor.LABEL_REPEATED then
        if type2(field.default_value) ~= "table" or #field.default_value ~= 0 then
            error2("Repeated field default value not empty list:" .. tostring2(field.default_value))
        end
        if field.cpp_type == FieldDescriptor.CPPTYPE_MESSAGE then
            message_type = field.message_type
            return function(message)
                return containers2.RepeatedCompositeFieldContainer(message._listener_for_children,
                    message_type)
            end
        end
        message_type = GetTypeChecker(field.cpp_type, field.type)
        return function(message)
            return containers2.RepeatedScalarFieldContainer(message._listener_for_children,
                message_type)
        end
    elseif field.cpp_type == FieldDescriptor.CPPTYPE_MESSAGE then
        message_type = field.message_type
        return function(message)
            result = ProtobufPool_Get(message_type._concrete_class)
            result._SetListener(message._listener_for_children)
            return result
        end
    else
        return function(message)
            return field.default_value
        end
    end
end

local function _AttachFieldHelpers(message_meta, field_descriptor)
    local is_repeated = field_descriptor.label == FieldDescriptor.LABEL_REPEATED
    local is_packed = field_descriptor.has_options and field_descriptor.GetOptions().packed
    rawset2(field_descriptor, "_encoder",
        TYPE_TO_ENCODER[field_descriptor.type](field_descriptor.number, is_repeated, is_packed))
    rawset2(field_descriptor, "_sizer",
        TYPE_TO_SIZER[field_descriptor.type](field_descriptor.number, is_repeated, is_packed))
    rawset2(field_descriptor, "_default_constructor",
        _DefaultValueConstructorForField(field_descriptor))

    local function AddDecoder(wiretype, is_packed)
        local tag_bytes = encoder2.TagBytes(field_descriptor.number, wiretype)
        message_meta._decoders_by_tag[tag_bytes] = TYPE_TO_DECODER[field_descriptor.type](field_descriptor.number,
            is_repeated, is_packed, field_descriptor, field_descriptor._default_constructor)
    end

    AddDecoder(FIELD_TYPE_TO_WIRE_TYPE2[field_descriptor.type], False)
    if is_repeated and IsTypePackable(field_descriptor.type) then
        AddDecoder(wire_format2.WIRETYPE_LENGTH_DELIMITED, True)
    end
end

local function _AddEnumValues(descriptor, message_meta)
    for _, enum_type in ipairs2(descriptor.enum_types) do
        for _, enum_value in ipairs2(enum_type.values) do
            message_meta._member[enum_value.name] = enum_value.number
        end
    end
end

local function _InitMethod(message_meta)
    return function()
        local self = {}
        self._cached_byte_size = 0
        self._cached_byte_size_dirty = false
        self._fields = {}
        self._is_present_in_parent = false
        self._listener = listener_mod.NullMessageListener()
        self._listener_for_children = listener_mod.Listener(self)
        return setmetatable2(self, message_meta)
    end
end

local function _AddPropertiesForRepeatedField(field, message_meta)
    local property_name = field.name
    message_meta._getter[property_name] = function(self)
        local field_value = self._fields[field]
        if field_value == nil then
            field_value = field._default_constructor(self)
            self._fields[field] = field_value
        end
        return field_value
    end
    message_meta._setter[property_name] = function(self)
        error2('Assignment not allowed to repeated field "' .. property_name
            .. '" in protocol message object.')
    end
end

local function _AddPropertiesForNonRepeatedCompositeField(field, message_meta)
    local property_name = field.name
    local message_type = field.message_type
    message_meta._getter[property_name] = function(self)
        local field_value = self._fields[field]
        if field_value == nil then
            field_value = ProtobufPool_Get(message_type._concrete_class)
            field_value:_SetListener(self._listener_for_children)
            self._fields[field] = field_value
        end
        return field_value
    end
    message_meta._setter[property_name] = function(self, new_value)
        error2("Assignment not allowed to composite field" .. property_name
            .. "in protocol message object.")
    end
end

local function _AddPropertiesForNonRepeatedScalarField(field, message)
    local property_name = field.name
    local type_checker = GetTypeChecker(field.cpp_type, field.type)
    local default_value = field.default_value
    message._getter[property_name] = function(self)
        local value = self._fields[field]
        if value == nil then
            return default_value
        else
            return self._fields[field]
        end
    end
    message._setter[property_name] = function(self, new_value)
        type_checker(new_value)
        self._fields[field] = new_value
        if not self._cached_byte_size_dirty then
            message._member._Modified(self)
        end
    end
end

local function _AddPropertiesForField(field, message_meta)
    constant_name = field.name:upper() .. "_FIELD_NUMBER"
    message_meta._member[constant_name] = field.number
    if field.label == FieldDescriptor.LABEL_REPEATED then
        _AddPropertiesForRepeatedField(field, message_meta)
    elseif field.cpp_type == FieldDescriptor.CPPTYPE_MESSAGE then
        _AddPropertiesForNonRepeatedCompositeField(field, message_meta)
    else
        _AddPropertiesForNonRepeatedScalarField(field, message_meta)
    end
end

local _ED_meta = {
    __index = function(self, extension_handle)
        local _extended_message = rawget2(self, "_extended_message")
        local value = _extended_message._fields[extension_handle]
        if value ~= nil then
            return value
        end
        if extension_handle.label == FieldDescriptor.LABEL_REPEATED then
            value = extension_handle._default_constructor(self._extended_message)
            _extended_message._fields[extension_handle] = value
            return value
        end
        if extension_handle.cpp_type == FieldDescriptor.CPPTYPE_MESSAGE then
            value = ProtobufPool_Get(extension_handle.message_type._concrete_class)
            value:_SetListener(_extended_message._listener_for_children)
            _extended_message._fields[extension_handle] = value
            return value
        else
            return extension_handle.default_value
        end
    end,
    __newindex = function(self, extension_handle, value)
        local _extended_message = rawget2(self, "_extended_message")
        if extension_handle.label == FieldDescriptor.LABEL_REPEATED
            or extension_handle.cpp_type == FieldDescriptor.CPPTYPE_MESSAGE then
            error2('Cannot assign to extension "' .. extension_handle.full_name
                .. '" because it is a repeated or composite type.')
        end
        local type_checker = GetTypeChecker(extension_handle.cpp_type, extension_handle.type)
        type_checker.CheckValue(value)
        _extended_message._fields[extension_handle] = value
        _extended_message._Modified()
    end
}

local function _ExtensionDict(message)
    local o = {}
    o._extended_message = message
    return setmetatable2(o, _ED_meta)
end

local function _AddPropertiesForFields(descriptor, message_meta)
    for _, field in ipairs2(descriptor.fields) do
        _AddPropertiesForField(field, message_meta)
    end
    if descriptor.is_extendable then
        function message_meta._getter:Extensions()
            return _ExtensionDict(self)
        end
    end
end

local function _AddPropertiesForExtensions(descriptor, message_meta)
    local extension_dict = descriptor._extensions_by_name
    for extension_name, extension_field in pairs2(extension_dict) do
        local constant_name = string2.upper(extension_name) .. "_FIELD_NUMBER"
        message_meta._member[constant_name] = extension_field.number
    end
end

local function _AddStaticMethods(message_meta)
    function message_meta._member.RegisterExtension(extension_handle)
        extension_handle.containing_type = message_meta._descriptor
        _AttachFieldHelpers(message_meta, extension_handle)
        if message_meta._extensions_by_number[extension_handle.number] == nil then
            message_meta._extensions_by_number[extension_handle.number] = extension_handle
        else
            error2(string2.format('Extensions "%s" and "%s" both try to extend message type "%s" with field number %d.',
                extension_handle.full_name, actual_handle.full_name,
                message_meta._descriptor.full_name, extension_handle.number))
        end
        message_meta._extensions_by_name[extension_handle.full_name] = extension_handle
    end

    function message_meta._member.FromString(s)
        local message = message_meta._member.__call()
        message.MergeFromString(s)
        return message
    end
end

local function _IsPresent(descriptor, value)
    if descriptor.label == FieldDescriptor.LABEL_REPEATED then
        return value
    end
    if descriptor.cpp_type == FieldDescriptor.CPPTYPE_MESSAGE then
        return value._is_present_in_parent
    else
        return true
    end
end

local function _AddListFieldsMethod(message_descriptor, message_meta)
    function message_meta._member:ListFields()
        local function list_field(fields)
            local f, s, v = pairs2(self._fields)

            local function iter(a, i)
                local descriptor, value
                repeat
                    descriptor, value = f(a, i)
                    if descriptor == nil then
                        return
                    end
                until _IsPresent(descriptor, value)
                return descriptor, value
            end

            return iter, s, v
        end

        return list_field(self._fields)
    end
end

local function _AddHasFieldMethod(message_descriptor, message_meta)
    local singular_fields = {}
    for _, field2 in ipairs2(message_descriptor.fields) do
        if field2.label ~= FieldDescriptor.LABEL_REPEATED then
            singular_fields[field2.name] = field2
        end
    end

    function message_meta._member:HasField(field_name)
        field = singular_fields[field_name]
        if field == nil then
            error2('Protocol message has no singular "' .. field_name .. '" field.')
        end
        if field.cpp_type ~= FieldDescriptor.CPPTYPE_MESSAGE then
            return self._fields[field]
        end
        value = self._fields[field]
        local _is_present_in_parent
        if value == nil then
            _is_present_in_parent = false
        else
            _is_present_in_parent = value._is_present_in_parent
        end
        return _is_present_in_parent
    end
end

local function _AddClearFieldMethod(message_descriptor, message_meta)
    function message_meta._member:ClearField(field_name)
        if message_descriptor.fields_by_name[field_name] == nil then
            error2('Protocol message has no "' .. field_name .. '" field.')
        end
        if self._fields[field] then
            self._fields[field] = nil
        end
        message_meta._member._Modified(self)
    end
end

local function _AddClearExtensionMethod(message_meta)
    function message_meta._member:ClearExtension(extension_handle)
        if self._fields[extension_handle] == nil then
            self._fields[extension_handle] = nil
        end
        message_meta._member._Modified(self)
    end
end

local REPEATED_LABEL = FieldDescriptor.LABEL_REPEATED

local function _AddBackToPool(self)
    if not self._fields then
        return
    end
    do
        local class, poolNum = nil
        for k, v in pairs2(self._fields) do
            if k.type == MessageType then
                class = k.message_type._concrete_class
                poolNum = class.PoolNum
                if k.label == REPEATED_LABEL then
                    for i = 1, #v do
                        _AddBackToPool(v[i])
                        ProtobufPool_Add(class, v[i], poolNum)
                        v[i] = nil
                    end
                    if v._message_descriptor ~= nil then
                        v._isActive = false
                        ProtobufPool_Add(1, v)
                    end
                else
                    _AddBackToPool(v)
                    ProtobufPool_Add(class, v, poolNum)
                end
            end
            self._fields[k] = nil
        end
    end
end

local function _AddClearMethod(message_descriptor, message_meta)
    function message_meta._member:Clear()
        _AddBackToPool(self)
        message_meta._member._Modified(self)
    end
end

local function _AddStrMethod(message_meta)
    local format = text_format2.msg_format

    function message_meta:__tostring()
        return format(self)
    end
end

local function _AddHasExtensionMethod(message_meta)
    function message_meta._member:HasExtension(extension_handle)
        if extension_handle.label == FieldDescriptor.LABEL_REPEATED then
            error2(extension_handle.full_name .. " is repeated.")
        end
        if extension_handle.cpp_type ~= FieldDescriptor.CPPTYPE_MESSAGE then
            return self._fields[extension_handle]
        end
        value = self._fields[extension_handle]
        local _is_present_in_parent
        if value == nil then
            _is_present_in_parent = false
        else
            _is_present_in_parent = value._is_present_in_parent
        end
        return _is_present_in_parent
    end
end

local function _AddSetListenerMethod(message_meta)
    function message_meta._member:_SetListener(listener)
        if listener == nil then
            self._listener = listener
        else
            self._listener = listener_mod.NullMessageListener()
        end
    end
end

local function _AddByteSizeMethod(message_descriptor, message_meta)
    function message_meta._member:ByteSize()
        if not self._cached_byte_size_dirty then
            return self._cached_byte_size
        end
        local size = 0
        for field_descriptor, field_value in message_meta._member.ListFields(self) do
            size = field_descriptor._sizer(field_value) + size
        end
        self._cached_byte_size = size
        self._cached_byte_size_dirty = false
        self._listener_for_children.dirty = false
        return size
    end
end

local function _AddSerializeToStringMethod(message_descriptor, message_meta)
    function message_meta._member:SerializeToString()
        if not message_meta._member.IsInitialized(self) then
            error2("Message is missing required fields: "
                .. table2.concat(message_meta._member.FindInitializationErrors(self), ","))
        end
        return message_meta._member.SerializePartialToString(self)
    end

    function message_meta._member:SerializeToIOString(iostring)
        if not message_meta._member.IsInitialized(self) then
            error2("Message is missing required fields: "
                .. table2.concat(message_meta._member.FindInitializationErrors(self), ","))
        end
        return message_meta._member.SerializePartialToIOString(self, iostring)
    end
end

local function _AddSerializePartialToStringMethod(message_descriptor, message_meta)
    local concat = table2.concat

    local function _internal_serialize(self, write_bytes)
        for field_descriptor, field_value in message_meta._member.ListFields(self) do
            field_descriptor._encoder(write_bytes, field_value)
        end
    end

    local function _serialize_partial_to_iostring(self, iostring)
        local w = iostring.write

        local function write(value)
            w(iostring, value)
        end

        _internal_serialize(self, write)
    end

    local function _serialize_partial_to_string(self)
        local out = {}

        local function write(value)
            out[#out + 1] = value
        end

        _internal_serialize(self, write)
        return concat(out)
    end

    message_meta._member._InternalSerialize = _internal_serialize
    message_meta._member.SerializePartialToIOString = _serialize_partial_to_iostring
    message_meta._member.SerializePartialToString = _serialize_partial_to_string
end

local function _AddMergeFromStringMethod(message_descriptor, message_meta)
    local ReadTag = decoder2.ReadTag
    local SkipField = decoder2.SkipField
    local decoders_by_tag = message_meta._decoders_by_tag

    local function _internal_parse(self, buffer, pos, pend)
        message_meta._member._Modified(self)
        local field_dict = self._fields
        local tag_bytes, new_pos, field_decoder = nil
        while pos ~= pend do
            tag_bytes, new_pos = ReadTag(buffer, pos)
            field_decoder = decoders_by_tag[tag_bytes]
            if field_decoder == nil then
                new_pos = SkipField(buffer, new_pos, pend, tag_bytes, message_descriptor.name)
                if new_pos == -1 then
                    return pos
                end
                pos = new_pos
            else
                pos = field_decoder(buffer, new_pos, pend, self, field_dict)
            end
        end
        return pos
    end

    message_meta._member._InternalParse = _internal_parse

    local function internal_parse1(self, address, offset, len)
        message_meta._member._Modified(self)
        local field_dict = self._fields
        local tag_bytes, new_pos, field_decoder = nil
        while pos ~= len do
            tag_bytes, new_pos = ReadTag(address, offset)
            field_decoder = decoders_by_tag[tag_bytes]
            if field_decoder == nil then
                new_pos = SkipField(buffer, new_pos, len, tag_bytes, message_descriptor.name)
                if new_pos == -1 then
                    return pos
                end
                pos = new_pos
            else
                pos = field_decoder(buffer, new_pos, len, self, field_dict)
            end
        end
        return pos
    end

    message_meta._member._InternalParse1 = internal_parse1

    local function merge_from_string(self, serialized)
        local length = #serialized
        if _internal_parse(self, serialized, 0, length) ~= length then
            error2("Unexpected end-group tag.")
        end
        return length
    end

    message_meta._member.MergeFromString = merge_from_string

    local function merge_from_string1(self, address, offset, len)
        local length = len
        if internal_parse1(self, address, offset, length) ~= length then
            error2("Unexpected end-group tag.")
        end
        return length
    end

    message_meta._member.MergeFromString1 = merge_from_string1

    function message_meta._member:ParseFromString(serialized)
        message_meta._member.Clear(self)
        merge_from_string(self, serialized)
    end

    function message_meta._member:ParseFromString1(address, offset, len)
        message_meta._member.Clear(self)
        merge_from_string1(self, address, offset, len)
    end
end

local function _AddIsInitializedMethod(message_descriptor, message_meta)
    local required_fields = {}
    for _, field in ipairs2(message_descriptor.fields) do
        if field.label == FieldDescriptor.LABEL_REQUIRED then
            required_fields[#required_fields + 1] = field
        end
    end

    function message_meta._member:IsInitialized(errors)
        for _, field in ipairs2(required_fields) do
            if self._fields[field] == nil
                or field.cpp_type == FieldDescriptor.CPPTYPE_MESSAGE
                    and not self._fields[field]._is_present_in_parent then
                if errors ~= nil then
                    errors[#errors + 1] = message_meta._member.FindInitializationErrors(self)
                end
                return false
            end
        end
        for field, value in pairs2(self._fields) do
            if field.cpp_type == FieldDescriptor.CPPTYPE_MESSAGE then
                if field.label == FieldDescriptor.LABEL_REPEATED then
                    for _, element in ipairs2(value) do
                        if not element:IsInitialized() then
                            if errors ~= nil then
                                errors[#errors + 1] = message_meta._member.FindInitializationErrors(self)
                            end
                            return false
                        end
                    end
                elseif value._is_present_in_parent and not value:IsInitialized() then
                    if errors ~= nil then
                        errors[#errors + 1] = message_meta._member.FindInitializationErrors(self)
                    end
                    return false
                end
            end
        end
        return true
    end

    function message_meta._member:FindInitializationErrors()
        local errors = {}
        for _, field in ipairs2(required_fields) do
            if not message_meta._member.HasField(self, field.name) then
                errors.append(field.name)
            end
        end
        for field, value in message_meta._member.ListFields(self) do
            if field.cpp_type == FieldDescriptor.CPPTYPE_MESSAGE then
                if field.is_extension then
                    name = io:format("(%s)", field.full_name)
                else
                    name = field.name
                end
                if field.label == FieldDescriptor.LABEL_REPEATED then
                    for i, element in ipairs2(value) do
                        prefix = io:format("%s[%d].", name, i)
                        sub_errors = element:FindInitializationErrors()
                        for _, e in ipairs2(sub_errors) do
                            errors[#errors + 1] = prefix .. e
                        end
                    end
                else
                    prefix = name .. "."
                    sub_errors = value:FindInitializationErrors()
                    for _, e in ipairs2(sub_errors) do
                        errors[#errors + 1] = prefix .. e
                    end
                end
            end
        end
        return errors
    end
end

local function _AddMergeFromMethod(message_meta)
    local LABEL_REPEATED = FieldDescriptor.LABEL_REPEATED
    local CPPTYPE_MESSAGE = FieldDescriptor.CPPTYPE_MESSAGE

    function message_meta._member:MergeFrom(msg)
        assert2(msg ~= self)
        message_meta._member._Modified(self)
        local fields = self._fields
        for field, value in pairs2(msg._fields) do
            if field.label == LABEL_REPEATED or field.cpp_type == CPPTYPE_MESSAGE then
                field_value = fields[field]
                if field_value == nil then
                    field_value = field._default_constructor(self)
                    fields[field] = field_value
                end
                field_value:MergeFrom(value)
            else
                self._fields[field] = value
            end
        end
    end
end

local function _AddMessageMethods(message_descriptor, message_meta)
    _AddListFieldsMethod(message_descriptor, message_meta)
    _AddHasFieldMethod(message_descriptor, message_meta)
    _AddClearFieldMethod(message_descriptor, message_meta)
    if message_descriptor.is_extendable then
        _AddClearExtensionMethod(message_meta)
        _AddHasExtensionMethod(message_meta)
    end
    _AddClearMethod(message_descriptor, message_meta)
    _AddStrMethod(message_meta)
    _AddSetListenerMethod(message_meta)
    _AddByteSizeMethod(message_descriptor, message_meta)
    _AddSerializeToStringMethod(message_descriptor, message_meta)
    _AddSerializePartialToStringMethod(message_descriptor, message_meta)
    _AddMergeFromStringMethod(message_descriptor, message_meta)
    _AddIsInitializedMethod(message_descriptor, message_meta)
    _AddMergeFromMethod(message_meta)
end

local function _AddPrivateHelperMethods(message_meta)
    local function Modified(self)
        if not self._cached_byte_size_dirty then
            self._cached_byte_size_dirty = true
            self._listener_for_children.dirty = true
            self._is_present_in_parent = true
            self._listener:Modified()
        end
    end

    message_meta._member._Modified = Modified
    message_meta._member.SetInParent = Modified
end

local function property_getter(message_meta)
    local getter = message_meta._getter
    local member = message_meta._member
    return function(self, property)
        local g = getter[property]
        if g then
            return g(self)
        else
            return member[property]
        end
    end
end

local function property_setter(message_meta)
    local setter = message_meta._setter
    return function(self, property, value)
        local s = setter[property]
        if s then
            s(self, value)
        else
            error2(property .. " not found")
        end
    end
end

function _AddClassAttributesForNestedExtensions(descriptor, message_meta)
    local extension_dict = descriptor._extensions_by_name
    for extension_name, extension_field in pairs2(extension_dict) do
        message_meta._member[extension_name] = extension_field
    end
end

local function Message(descriptor)
    local message_meta = {}
    message_meta._decoders_by_tag = {}
    rawset2(descriptor, "_extensions_by_name", {})
    for _, k in ipairs2(descriptor.extensions) do
        descriptor._extensions_by_name[k.name] = k
    end
    rawset2(descriptor, "_extensions_by_number", {})
    for _, k in ipairs2(descriptor.extensions) do
        descriptor._extensions_by_number[k.number] = k
    end
    message_meta._descriptor = descriptor
    message_meta._extensions_by_name = {}
    message_meta._extensions_by_number = {}
    message_meta._getter = {}
    message_meta._setter = {}
    message_meta._member = {}
    local ns = setmetatable2({}, message_meta._member)
    message_meta._member.__call = _InitMethod(message_meta)
    message_meta._member.__index = message_meta._member
    message_meta._member.type = ns
    if rawget2(descriptor, "_concrete_class") ~= nil then
        _AddEnumValues(descriptor, message_meta)
        _AddClassAttributesForNestedExtensions(descriptor, message_meta)
        _AddPropertiesForFields(descriptor, message_meta)
        _AddPropertiesForExtensions(descriptor, message_meta)
        _AddStaticMethods(message_meta)
        _AddMessageMethods(descriptor, message_meta)
        _AddPrivateHelperMethods(message_meta)
        message_meta.__index = property_getter(message_meta)
        message_meta.__newindex = property_setter(message_meta)
        return ns
    end
    rawset2(descriptor, "_concrete_class", ns)
    for k, field in ipairs2(descriptor.fields) do
        _AttachFieldHelpers(message_meta, field)
    end
    _AddEnumValues(descriptor, message_meta)
    _AddClassAttributesForNestedExtensions(descriptor, message_meta)
    _AddPropertiesForFields(descriptor, message_meta)
    _AddPropertiesForExtensions(descriptor, message_meta)
    _AddStaticMethods(message_meta)
    _AddMessageMethods(descriptor, message_meta)
    _AddPrivateHelperMethods(message_meta)
    message_meta.__index = property_getter(message_meta)
    message_meta.__newindex = property_setter(message_meta)
    return ns
end

_M.Message = Message
