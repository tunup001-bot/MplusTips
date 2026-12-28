local _, ns = ...

-- 영문으로 뜨는 경고(사설서버/한글 미지원 보스 모듈)를 한글 스킬로 인식하기 위한 영문 이름표
-- { "영문 이름" = "한글 스킬 이름(Data.lua 의 <스킬>)" }  띄어쓰기/대소문자/숫자는 무시하고 찾음
-- 목록에 없는 영문 경고는 /mpt alias 한글스킬이름 으로 직접 연결할 수 있음 (한 번만 하면 저장됨)
ns.enAliases = {
  -- 공결탑 제나스
  ["Reflux Charge"]        = "역류 돌진",
  ["Corespark Detonation"] = "핵심불꽃 폭발",
  -- 마법학자의 정원
  ["Runic Mark"]           = "룬 징표",
  ["Neural Link"]          = "신경 연결",
  ["Astral Grasp"]         = "천공의 손아귀",
  ["Devouring Entropy"]    = "엔트로피 포식",
  -- 마이사라 동굴
  ["Carrion Swoop"]        = "썩어가는 강하",
  -- 윈드러너 첨탑
  ["Burning Gale"]         = "불타는 강풍",
  ["Curse of Darkness"]    = "어둠의 저주",
  ["Heaving Yank"]         = "힘껏 당기기",
  ["Intimidating Shout"]   = "위협의 외침",
  -- 알게타르 대학
  ["Arcane Orbs"]          = "비전 보주",
  ["Arcane Orb"]           = "비전 보주",
  ["Mana Bombs"]           = "마나 폭탄",
  ["Mana Bomb"]            = "마나 폭탄",
  ["Arcane Fissure"]       = "비전 균열",
  ["Germinate"]            = "발아",
  ["Deafening Screech"]    = "귀청 터질듯한 비명",
  ["Overwhelming Power"]   = "압도적인 힘",
  -- 삼두정의 권좌
  ["Phase Dash"]           = "위상 질주",
  ["Collapsing Void"]      = "공허의 폭풍",
  -- 하늘탑
  ["Gale Surge"]           = "강풍의 쇄도",
  ["Searing Quills"]       = "타오르는 깃털",
  ["Lens Flare"]           = "렌즈 반사광",
  -- 사론의 구덩이
  ["Throw Saronite"]       = "사로나이트 던지기",
  ["Glacial Overload"]     = "빙하 과잉",
  ["Rime Blast"]           = "서릿발 작렬",
}
