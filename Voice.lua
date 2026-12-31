local _, ns = ...

-- 게임 내장 TTS 로 기믹 문구 읽기
local function VoiceID()
  local list = C_VoiceChat.GetTtsVoices and C_VoiceChat.GetTtsVoices() or {}
  for _, v in ipairs(list) do
    if v.name:find("Korean") or v.name:find("한국") or v.name:find("Heami") then return v.voiceID end
  end
  return list[1] and list[1].voiceID
end

function ns.Speak(text)
  if not C_VoiceChat or not C_VoiceChat.SpeakText then return false end
  local id = VoiceID()
  if not id then return false end
  text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|T.-|t", ""):gsub("[<>]", "")
  -- 클라이언트 버전에 따라 인자 개수가 다르다
  return pcall(C_VoiceChat.SpeakText, id, text, 0, 100)
    or pcall(C_VoiceChat.SpeakText, id, text, 1, 0, 100)
end
