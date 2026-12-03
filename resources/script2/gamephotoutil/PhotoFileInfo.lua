-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/GamePhotoUtil/PhotoFileInfo.txt

PhotoFileInfo = {}
PhotoFileInfo.PictureFormat = { JPG = "jpg", PNG = "png", BMP = "bmp" }
PhotoFileInfo.Extension = "jpg"
if not BranchMgr.IsChina() and not BranchMgr.IsJapan() then
    PhotoFileInfo.Extension = "png"
end
PhotoFileInfo.OldExtension = "png"
local fileHead = {}
local pngFileHead = { 137, 80, 78, 71, 13, 10, 26, 10 }

function PhotoFileInfo.GetPictureFormat(file_bytes)
    TableUtility.ArrayClear(fileHead)
    for i = 1, 8 do
        table.insert(fileHead, file_bytes[i])
    end
    if file_head[1] == 216 then
        return PhotoFileInfo.PictureFormat.JPG
    end
    if file_head[1] == 77 then
        return PhotoFileInfo.PictureFormat.BMP
    end
    if file_head[1] ~= 137 or not table.EqualTo(file_head, pngFileHead) then
        return PhotoFileInfo.PictureFormat.JPG
    else
        return PhotoFileInfo.PictureFormat.PNG
    end
end
