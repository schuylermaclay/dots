-- https://dev.to/mcrowder65/configuring-your-mac-to-display-the-wifi-name-on-the-menu-bar-3p8b
-- requires location services to be enabled for HS TODO need a way to prompt https://github.com/Hammerspoon/hammerspoon/issues/3537
wifiMenu = hs.menubar.new()

-- array of ssids to truncate
local homeSsids = { "wireless5life", "Bluff_House", "MaclayHome" }

-- refresh on click
wifiMenu:setClickCallback(function()
  ssidChanged()
end)

function getDisplayWifiName(wifiName)
  print("wifiName in getDisplayWifiName: ", wifiName)
  -- Check if wifiName is in homeSsids
  local isHomeSsid = false
  for _, ssid in ipairs(homeSsids) do
    if ssid == wifiName then
      isHomeSsid = true
      break
    end
  end

  if isHomeSsid then
    wifiName = "~"
    print("choosing ~")
  elseif wifiName == nil then
    wifiName = "no ssid"
  end

  return wifiName:sub(1, 8)
end

function ssidChanged()
  local wifiName = hs.wifi.currentNetwork()
  print("wifiName: ", wifiName)
  local displayWifiName = getDisplayWifiName(wifiName)
  print("displayWifiName: ", displayWifiName)
  wifiMenu:setTitle(displayWifiName)
end

function init()
  local wifiName = hs.wifi.currentNetwork()
  print("wifiName init: ", wifiName)

  -- if home truncate ssid
  local displayWifiName = getDisplayWifiName(wifiName)
  print("displayWifiName init: ", displayWifiName)
  wifiMenu:setTitle(displayWifiName)
end

init()

-- TODO: add something on click/up down mb/s etc
wifiWatcher = hs.wifi.watcher.new(ssidChanged):start()
