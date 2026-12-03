-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/ServantReservationItemData.txt

ServantReservationItemData = class("ServantReservationItemData")

function ServantReservationItemData:ctor(serverData)
    self.date = serverData.date
    self.actIDs = serverData.actids
end
