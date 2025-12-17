-- ChatLogger.lua

-- Default Configuration
local default_config = {
    monitored_channels = {
        ["SAY"] = true,
        ["YELL"] = true,
        ["GUILD"] = true,
        ["OFFICER"] = true,
        ["World"] = true,
        ["world"] = true
    }
}

-- Initialize Variables
ChatLogger_DB = ChatLogger_DB or {}
ChatLogger_Config = ChatLogger_Config or {}

-- Create Frame for Events
local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("CHAT_MSG_SAY")
frame:RegisterEvent("CHAT_MSG_YELL")
frame:RegisterEvent("CHAT_MSG_GUILD")
frame:RegisterEvent("CHAT_MSG_OFFICER")
frame:RegisterEvent("CHAT_MSG_CHANNEL")

-- Helper Function: Print Message
local function Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cff00ccff[ChatLogger]|r " .. msg)
end

-- Event Handler
frame:SetScript("OnEvent", function()
    if event == "ADDON_LOADED" and arg1 == "ChatLogger" then
        -- Initialize Config if empty
        for k, v in pairs(default_config.monitored_channels) do
            if ChatLogger_Config[k] == nil then
                ChatLogger_Config[k] = v
            end
        end
        Print("Loaded. Type /cl or /chatlogger for commands.")
        
    elseif strsub(event, 1, 9) == "CHAT_MSG_" then
        local message = arg1
        local sender = arg2
        local channel = event -- Default to event name
        local channelName = arg9 -- Only for CHAT_MSG_CHANNEL

        -- Determine Channel Name and Filter
        if event == "CHAT_MSG_CHANNEL" then
            channel = channelName
             -- Auto-add "World" channels if encountered and not tracking
            if strfind(strlower(channel), "world") and ChatLogger_Config[channel] == nil then
                 ChatLogger_Config[channel] = true
                 Print("Auto-added channel: " .. channel)
            end
            
            if not ChatLogger_Config[channel] then return end
        else
            -- Simplify event names for standard channels
            if event == "CHAT_MSG_SAY" then channel = "SAY" end
            if event == "CHAT_MSG_YELL" then channel = "YELL" end
            if event == "CHAT_MSG_GUILD" then channel = "GUILD" end
            if event == "CHAT_MSG_OFFICER" then channel = "OFFICER" end
            
            if not ChatLogger_Config[channel] then return end
        end

        -- Record Message
        local entry = {
            timestamp = date("%Y-%m-%d %H:%M:%S"),
            channel = channel,
            sender = sender,
            message = message
        }
        tinsert(ChatLogger_DB, entry)
    end
end)

-- Slash Commands
SLASH_CHATLOGGER1 = "/chatlogger"
SLASH_CHATLOGGER2 = "/cl"
SlashCmdList["CHATLOGGER"] = function(msg)
    local cmd, arg = string.find(msg, "^(%S*)%s*(.*)$")
    if not cmd then return end
    cmd = strlower(string.sub(msg, cmd, cmd))

    if msg == "save" then
        Print("Current Session Logs: " .. table.getn(ChatLogger_DB) .. " entries.")
        Print("To force save to disk, please Reload UI (/reload) or Log Out.")
    elseif msg == "clear" then
        ChatLogger_DB = {}
        Print("Buffer cleared.")
    elseif string.sub(msg, 1, 3) == "add" then
        local _, _, chan = string.find(msg, "^add%s+(.+)$")
        if chan then
            ChatLogger_Config[chan] = true
            Print("Now monitoring channel: " .. chan)
        else
            Print("Usage: /cl add <channel_name>")
        end
    elseif msg == "status" then
        Print("Monitored Channels:")
        for k, v in pairs(ChatLogger_Config) do
            if v then Print("- " .. k) end
        end
        Print("Total Logged Entries: " .. table.getn(ChatLogger_DB))
    else
        Print("Commands:")
        Print("/cl save - Check status and reminder to save")
        Print("/cl clear - Clear current logs")
        Print("/cl add <channel> - Add a channel to monitor")
        Print("/cl status - Show monitored channels and count")
    end
end
