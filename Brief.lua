local _, ns = ...

-- 간단 모드 문구. 줄 형식: { 역할, "한글", "English(파티 채팅 출력용)" }
-- 출처: 디시 WOW 리테일 갤러리 '한밤 1시즌 쐐기 간략정리(신던도)' 요약
-- A=모두(-로 표시) T=탱 D=딜 H=힐 I=차단
local T, A, H, D, I = "T", "A", "H", "D", "I"

ns.brief = {

ws = {
  entry = {
    { I, "방진파괴자 침묵 비명: CC로 끊기", "Phalanx Breaker: stop the Silencing Screech with CC (4s party silence)" },
    { I, "연쇄번개/어둠화살 차단", "Kick Chain Lightning and Shadow Bolt casters" },
    { T, "마법사 50%: 장판 밖으로", "Spellguard Magus at 50% makes a 99% damage-reduction zone: drag it out" },
  },
  bosses = {
    { { A, "내 원은 외곽에 깔기", "Drop your puddles at the edge" },
      { A, "브레스/회오리/돌풍 겹치면 생존기", "Use a personal defensive when Breath, Tornado and Gust overlap" },
      { H, "강풍 구간 광역 피해: 힐 쿨기", "Burning Gale phase: heavy raid damage, use a healing cooldown" } },
    { { A, "두 보스 동시에 처치", "Kill both bosses together" },
      { A, "내 원은 외곽에 깔기", "Drop your puddles at the edge" },
      { A, "당기기 화살표: 칼리스 맞게 유도", "Heaving Yank arrow: line it up so Kalis gets hit" },
      { A, "유령 12초 추격: CC/저주해제/점사", "Ghosts chase for 12s: CC, uncurse or kill them" },
      { D, "두 보스 체력 맞춰 딜 분배", "Split damage so both bosses stay even" },
      { H, "어둠의 저주 해제", "Dispel Curse of Darkness" } },
    { { A, "쫄 소환 시 보스 피해감소: 쫄 먼저", "Adds up = boss takes less damage: kill adds first" },
      { A, "위협의 외침: 아군 옆으로 (혼자면 공포)", "Intimidating Shout: stand next to an ally (alone = 6s fear)" },
      { D, "소환 쫄 점사 (번개 시전자 먼저)", "Focus the summoned adds (Chain Lightning caster first)" } },
    { { A, "화살강풍: 이동 말고 혼자 맞기", "Arrow Gale cone: do not move, take it alone" },
      { A, "동심원: 화살 밟아 점프, 착지 후 이동", "Rings: jump on an arrow, move right after landing" },
      { A, "파란 큰 원: 전기바닥 근처로", "Big blue circle: move next to the electric floor" } },
  },
},

mt = {
  energy = { [1] = true, [2] = true },
  entry = {
    { I, "변이/불덩이/공포파동 차단", "Kick Polymorph, Pyroblast and Terror Wave" },
    { T, "공허포식자 생존기", "Devouring Tyrant: use a defensive" },
    { A, "사서 접근 금지", "Do not walk close to the librarian" },
    { H, "움직이는 마법서 상시 광역: 힐 쿨기", "Animated Codex raid damage never stops: use healing cooldowns" },
  },
  bosses = {
    { { T, "구석에서 조금씩 움직이며 탱", "Tank in a corner, move a little at a time" },
      { A, "파란 구슬 몸으로 막기", "Block the blue orbs with your body" },
      { A, "먹으면 3초간 받는 피해 증가", "Eating an orb = more damage taken for 3s" } },
    { { A, "룬 징표: 시간차 두고 보라 바닥에서 해제", "Runic Mark: clear one at a time in the purple zone" },
      { A, "기력 100 침묵 끝나기 직전: 보라 바닥 안으로", "Energy 100 Silence: step into the purple zone just before it ends" } },
    { { A, "해파리를 보스에 붙여 광역", "Stack the jellyfish on the boss and AoE" },
      { A, "신경연결: 화살표 따라가 해파리와 부딪히기", "Neural Link: follow the arrow and touch the jellyfish" },
      { A, "천공의 손아귀: 끌려가지 않게 저항", "Astral Grasp: resist the pull" },
      { D, "해파리 체력 공유: 광역 딜", "Jellyfish share health: use AoE damage" } },
    { { A, "4구역에 1명씩", "One player in each of the 4 zones" },
      { A, "파란 바닥 원 공 던지면 몸으로 막기", "Block the ball thrown at your blue circle with your body" },
      { H, "엔트로피 포식 긴 사람 힐 집중", "Heal the players with the long Devouring Entropy debuff" } },
  },
},

mc = {
  entry = {
    { T, "암울한 척후병 5마리+ 터질 듯: 생존기", "Gloomy Scouts: if 5+ are about to pop, use a defensive" },
    { I, "주술 변이형 차단", "Kick hex-type casters" },
    { A, "영혼 구체 접촉 금지", "Do not touch the soul orbs" },
    { H, "수호 토템 상시 광역: 쿨기", "Totem aura does constant raid damage: use cooldowns" },
  },
  bosses = {
    { { A, "두 보스 동시에 처치", "Kill both bosses together" },
      { A, "질병 디버프 최대한 해제", "Dispel the disease debuff as much as possible" },
      { A, "부채꼴 탄막 대상: 이동 금지", "Cone barrage target: do not move" },
      { A, "강하 대상: 얼음덫 밟기", "Carrion Swoop target: step on the ice trap" },
      { D, "두 보스 체력 맞춰 딜 분배", "Split damage so both bosses stay even" },
      { H, "질병 디버프 해제", "Dispel the disease debuff" } },
    { { A, "유령 4명 추격: 서로 부딪히게", "4 players chased by ghosts: make them collide" },
      { A, "폭발 4초 디버프: 시간차로", "Explosion gives a 4s debuff: stagger them" },
      { A, "유령에 CC 사용", "Use CC on the ghosts" },
      { D, "유령 폭발 타이밍에 쫄 점사", "Focus the adds when the ghosts explode" } },
    { { T, "외곽에서 살살 드리블탱", "Kite it softly along the edge" },
      { A, "토템 최우선 점사", "Kill totems first" },
      { A, "유령 상태로 뛰어서 복귀: 다른 유령과 부딪히면 속박", "Running back as a ghost: touching another ghost roots you" },
      { A, "시전 중 악성영혼 CC/차단: 버프 중첩", "CC or kick casting Malignant Souls for a stacking buff" } },
  },
},

npx = {
  energy = { [1] = true, [3] = true },
  entry = {
    { A, "용제기술자 억제장 안에서 이동 금지", "Do not move inside the purple-arrow suppression field" },
    { A, "섬광박쥐 노란 바닥: 적을 밖으로 이동", "Flash bats leave a yellow puddle on death: pull mobs out (it heals them)" },
    { I, "무효화 전부 차단", "Kick every Nullify" },
    { H, "회로 예언자 상시 마나 광역: 쿨기", "Circuit Seer constant arcane damage: use cooldowns" },
  },
  bosses = {
    { { A, "역류돌진 대상: 보라 레이저 몸으로 막기", "Reflux Charge target: block the purple laser with your body" },
      { A, "X자 교차 중앙에 서면 한 번에 지움", "Stand at the X crossing to clear many lasers at once" },
      { A, "기력 100 폭발: 개인 생존기", "Energy 100 Corespark Detonation: personal defensive" } },
    { { I, "쫄 나오면 차단/점사", "Adds spawn: kick and focus them" },
      { A, "빛 바닥 위에서 보스 딜", "Stand on the light puddle and damage the boss" },
      { D, "빛 바닥 위에서 쿨기 딜", "Use cooldowns while standing on the light puddle" } },
    { { I, "노란뿔 없는 본체만 차단", "Kick only the real one (no yellow horn)" },
      { A, "분신 차단하면 광역 피해", "Kicking an image causes raid damage" },
      { D, "노란뿔 없는 본체만 점사", "Focus only the real one without the yellow horn" } },
  },
},

aa = {
  energy = { [1] = true, [2] = true },
  entry = {
    { I, "쇄도/강의/낙인 차단", "Kick Surge, Monotonous Lecture and Mystic Brand" },
    { T, "독수리 광폭 생존기", "Alpha Eagle: use a defensive for its enrage" },
    { A, "과풀링 주의", "Do not over-pull" },
  },
  bosses = {
    { { A, "보라 구체 몸으로 막기", "Block the purple orbs with your body" },
      { A, "먹으면 받는 피해 증가 20초", "Eating one = more damage taken for 20s" },
      { D, "2개 이상 먹으면 생존기", "Eating 2 or more: use a defensive" } },
    { { A, "발아: 쫄이 뭉쳐 나오게 이동", "Germinate: move so the adds spawn stacked" },
      { I, "큰 쫄(나뭇가지) 차단하며 점사", "Kick the big add (Ancient Branch) and focus it" },
      { A, "죽은 자리 옥색 원에서 디버프 지우기", "Stand in the teal circle where it died to clear the debuff" },
      { D, "큰 쫄(나뭇가지) 먼저 점사", "Focus the big add (Ancient Branch) first" } },
    { { A, "비명 시전 끝날 때 주문 금지", "Do not cast while Deafening Screech finishes" },
      { A, "황금 공 먹고 골대에서 엑스트라 버튼으로 던지기 (같은 골대에 3개)", "Pick up gold balls and throw them with the extra button at a goal (3 into the same goal)" } },
    { { A, "마력폭탄 큰 원: 외곽에서 해제 받기", "Arcane Bomb big circle: go to the edge and get dispelled" },
      { H, "마력폭탄 대상 해제", "Dispel the Arcane Bomb target" } },
  },
},

sot = {
  energy = { [3] = true },
  entry = {
    { A, "균열감시자: 파란 균열 옆에서 처치", "Rift Wardens: kill them next to the blue rifts" },
    { I, "공허소환사 소환 차단", "Kick Summon Voidcaller" },
    { A, "수호병 30야드 안", "Stay within 30 yards of the Rift Warden" },
    { H, "속박 소환사 상시 광역: 먼저 처치", "Bound Voidcaller constant raid damage: kill it first" },
  },
  bosses = {
    { { A, "쫄이 보스에 닿으면 광역: 이감/CC/광딜", "Adds touching the boss cause AoE: slow, CC or AoE them" },
      { A, "균열 4개 닫기", "Close all 4 rifts" },
      { D, "쫄 광딜/이감으로 보스에 못 닿게", "AoE or slow the adds so they cannot reach the boss" } },
    { { A, "위상질주: 파란 구슬 옆에서 터뜨리기", "Phase Dash: pop the blue orbs next to the boss" },
      { T, "남은 구슬: 탱이나 생존기 켠 딜러가 밟기", "Leftover orbs: tank or a DPS with a defensive steps on them" },
      { A, "출혈 걸리면 개인 생존기", "Bleed on you: personal defensive" },
      { I, "하얀 원 안 시전: 탱/근딜이 들어가 차단", "Kick the cast inside the white circle (tank or melee goes in)" },
      { D, "하얀 원 시전: 근딜이 들어가 차단", "Melee DPS go into the white circle to kick the cast" } },
    { { A, "촉수 쫄 빠르게 광딜", "Kill tentacle adds fast with AoE" },
      { A, "기력 100 공허폭풍: 보스 밑으로", "Energy 100 Collapsing Void: run under the boss" },
      { D, "촉수 쫄 광딜", "AoE the tentacle adds" } },
    { { A, "하얀 직선 브레스: 보라 구슬에 맞게 유도", "White beam: line it up so it hits the purple orbs" },
      { A, "구슬 다 터지고 시전 끝: 블러드 극딜", "Orbs gone and cast over: boss takes more damage, use Lust and burst" },
      { D, "시전 끝나면 블러드와 쿨기 극딜", "When the cast ends use Lust and cooldowns, burst" } },
  },
},

sky = {
  energy = { [2] = true },
  entry = {
    { I, "태양서제 눈부신 빛: 차단/CC", "Blinding Light (5s party stun): kick or CC it" },
    { A, "까마귀 넉백: 벽 등지고 서기", "Raven knockback: stand with a wall behind you" },
    { T, "칼날발톱 생존기", "Adorned Bladetalon: use a defensive" },
  },
  bosses = {
    { { A, "강풍의 쇄도: 넉백 낙사 주의", "Gale Surge knockback: watch the edges" },
      { H, "칼날 부채 출혈: 힐 쿨기/출혈 해제", "Fan of Blades bleed: healing cooldown or bleed dispel" } },
    { { A, "노란 레이저 몸으로 막기", "Block the yellow lasers with your body" },
      { A, "끝날 때 부채꼴 폭발 피하기", "Dodge the cone blast when it ends" },
      { A, "기력 100 초신성: 전체 생존기", "Energy 100 Supernova: raid defensive" },
      { H, "초신성: 힐 쿨기", "Supernova: healing cooldown" } },
    { { A, "쫄 점사: 죽은 자리 원 안 알은 부화", "Kill adds: an egg inside the red circle hatches" },
      { A, "타오르는 깃털: 기둥 뒤", "Searing Quills: hide behind the pillar" },
      { D, "쫄 즉시 점사", "Kill the adds immediately" } },
    { { A, "납치 쫄: 스턴/이감/점사", "Kidnapping add: stun, slow or kill it" },
      { A, "렌즈 반사광: 외곽 화염 바닥 조금씩 이동", "Lens Flare: lay fire puddles at the edge, move a little at a time" },
      { H, "작열 광선 3명 연속: 힐 집중", "Scorching Ray hits 3 players in a row: focus healing" } },
  },
},

pos = {
  energy = { [1] = true },
  entry = {
    { I, "얼음폭발 차단 (탱 아픔)", "Kick Icy Blast (it hurts the tank)" },
    { A, "글라시에스 냉동파열: 외곽에 깔기", "Glacieth Cryoburst: take it to the edge and drop puddles" },
    { I, "비전 폭발 전부 차단", "Kick every Netherburst" },
  },
  bosses = {
    { { A, "사로나이트 던지기: 본진 가까이에", "Throw Saronite: place it close to the group" },
      { T, "광석파괴자: 옥색 광석 옆으로", "Orebreaker: stand next to a teal ore" },
      { A, "빙하과잉: 광석 뒤 숨기", "Glacial Overload: hide behind an ore" },
      { H, "얼음 짓밟기 후 마법 디버프 즉시 해제", "Dispel the magic debuff right after Cryostomp" } },
    { { T, "외곽에서 조금씩 움직이며 바닥 깔기", "Tank on the edge, move a little and drop puddles" },
      { I, "쫄 차단하며 점사", "Kick the adds and focus them" },
      { A, "주시 잡히면 도망(드리블)", "Targeted by Ick: run around (kite)" } },
    { { A, "서릿발작렬 대상: 해골무덤 옆으로", "Rime Blast target: go next to a skeleton pile" },
      { T, "넉백 후 점프 공격: 이동기", "Knockback then leap: use a movement ability" },
      { I, "쫄 차단하며 광딜", "Kick the adds and AoE them" } },
  },
},

}
