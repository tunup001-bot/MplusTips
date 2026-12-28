local _, ns = ...

-- 2시즌 던전 (선택). 서버가 2시즌이 되면 MplusTips.toc 에서
-- "# Season2.lua" 앞의 "# " 를 지워서 켜세요. (공허흉터 투기장, 날로라크의 소굴, 눈부신 골짜기, 죽음의 골목)
local T, A, H, D, I = "T", "A", "H", "D", "I"

local dungeons = {
vsa = {
  name = "공허흉터 투기장", en = "Voidscar Arena", season = 2,
  match = { "공허흉터", "Voidscar" },
  entry = {
    { A, "보스 3명: 타즈라 > 아트로서스 > 차로누스" },
  },
  trash = {},
  bosses = {
    { name = "타즈라", en = "Taz'Rah", short = "타즈라", match = { "타즈라", "Taz" }, tips = {
      { A, "어둠의 균열에 끌려가지 않게 저항" },
      { A, "빨간 레이저 2방: 한 명이 앞을 막아 대신 맞기" },
      { A, "첫 방만 대신 맞고 바로 빠지기" },
    }},
    { name = "아트로서스", en = "Atroxus", short = "아트로서스", match = { "아트로서스", "Atroxus" }, tips = {
      { A, "쫄 나오면 점사" },
    }},
    { name = "차로누스", en = "Charonus", short = "차로누스", match = { "차로누스", "Charonus" }, tips = {
      { A, "발밑 파란 원: 맵 중앙에 깔기 (블랙홀 생성)" },
      { A, "파란 구체 추적: 블랙홀로 유도, 터질 때 생존기" },
      { A, "머리 위 파란 화살표: 넉백 뒤 연속 발사, 블랙홀이 대신 맞게 이동" },
    }},
  },
},

don = {
  name = "날로라크의 소굴", en = "Den of Nalorakk", season = 2,
  match = { "날로라크", "Nalorakk" },
  entry = {
    { A, "보스 3명: 비축광 > 겨울의 파수꾼 > 날로라크" },
  },
  trash = {},
  bosses = {
    { name = "비축광", en = "The Hoardmonger", short = "비축광", match = { "비축광", "Hoardmonger" }, tips = {
      { A, "녹색 작은 원은 터지기 전에 몸으로 먹기" },
      { A, "독 중첩: 생존기 쓰고 적당히 먹거나 해제" },
    }},
    { name = "겨울의 파수꾼", en = "Sentinel of Winter", short = "겨울파수꾼", match = { "겨울의 파수꾼", "Winter" }, tips = {
      { I, "쫄 2마리 차단하며 빠르게 점사" },
      { A, "쫄 죽은 자리 얼음 바닥: 넉백(영원의 겨울) 오면 그 위로" },
      { A, "하얀 작은 원은 터지기 전에 몸으로 먹기" },
    }},
    { name = "날로라크", en = "Nalorakk", short = "날로라크", match = { "날로라크", "Nalorakk" }, tips = {
      { A, "발밑 큰 옥색 원: 외곽에 깔기 (약산개)" },
      { T, "압도적인 맹공: 줄자라(아군 NPC) 뒤로 숨기" },
      { A, "유령곰은 몸으로 막기 (줄자라에 닿으면 중첩 광역 피해)" },
    }},
  },
},

tbv = {
  name = "눈부신 골짜기", en = "The Blinding Vale", season = 2,
  match = { "눈부신 골짜기", "Blinding Vale" },
  entry = {
    { A, "보스 4명: 빛송이 삼위일체 > 이쿠즈 > 루이아 > 지케트" },
  },
  trash = {},
  bosses = {
    { name = "빛송이 삼위일체", en = "Lightbloom Trinity", short = "빛송이", match = { "빛송이", "Lightbloom" }, tips = {
      { A, "노란 광선이 켜지면 생존기 쓰고 꽃 앞을 몸으로 막아 꽃이 피지 않게" },
    }},
    { name = "빛 사냥꾼 이쿠즈", en = "Ikuzz the Light Hunter", short = "이쿠즈", match = { "이쿠즈", "Ikuzz" }, tips = {
      { A, "뭉쳐 있다가 발구르기 4초 뒤 뿌리묶기: 뿌리 광딜" },
      { A, "추격 대상: 도망치며 보스가 바닥 뿌리를 밟게 유도" },
    }},
    { name = "빛의 감시자 루이아", en = "Lightwarden Ruia", short = "루이아", match = { "루이아", "Ruia" }, tips = {
      { A, "노란 작은 원: 외곽에 깔고 회오리 피하기" },
      { A, "브레스 대상: 이동하지 말고 혼자 맞기" },
    }},
    { name = "지케트", en = "Ziekket", short = "지케트", match = { "지케트", "Ziekket" }, tips = {
      { A, "쫄 6마리 광딜, 빛구슬이 보스에 닿기 전에 몸으로 먹기 (공격/치유 10% 중첩)" },
      { A, "집중된 빛줄기를 죽은 쫄에 맞히면 부활 안 함" },
    }},
  },
},

mr = {
  name = "죽음의 골목", en = "Murder Row", season = 2,
  match = { "죽음의 골목", "Murder Row" },
  entry = {
    { A, "시작: 미니맵의 끄나풀 4명을 찾아 말 걸기" },
  },
  trash = {},
  bosses = {
    { name = "키스티아 마나하트", en = "Kystia Manaheart", short = "키스티아", match = { "키스티아", "Kystia" }, tips = {
      { A, "본체는 피해 감소: 냠냠이 체력 20%에 본체 피증 > 극딜" },
      { A, "분신 광역: CC 걸면 사라짐" },
    }},
    { name = "자엔 블레이드소로우", en = "Zaen Bladesorrow", short = "자엔", match = { "자엔", "Zaen" }, tips = {
      { A, "레이저 조준되면 통 뒤로 숨기 (1인 1통)" },
      { A, "불폭탄 대상이 통 옆에 가면 통이 사라짐" },
      { A, "초록 물 쏟는 통은 없애기" },
    }},
    { name = "파멸자 자투스", en = "Xathuux the Annihilator", short = "자투스", match = { "자투스", "Xathuux" }, tips = {
      { A, "던진 도끼가 광역 피해: 도끼 점사" },
    }},
    { name = "리시엘 신더퓨리", en = "Lithiel Cinderfury", short = "리시엘", match = { "리시엘", "Lithiel" }, tips = {
      { A, "차원문 설치 후 도망 > 동심원: 바로 안 따라가고 쫄 전부 처치 후 차원문" },
      { A, "쫄이 뭉쳐 생성되게 파티가 미리 뭉치기" },
    }},
  },
},


}

local brief = {

vsa = {
  entry = {
    { A, "보스 3명: 타즈라 > 아트로서스 > 차로누스", "3 bosses in order: Taz'Rah, Atroxus, Charonus" },
  },
  bosses = {
    { { A, "어둠의 균열에 끌려가지 않게 저항", "Resist being pulled by the Dark Rift" },
      { A, "빨간 레이저 2방: 한 명이 앞을 막아 대신 맞기", "Red laser hits twice: one player blocks it and takes the hit for the group" },
      { A, "첫 방만 대신 맞고 바로 빠지기", "Take only the first hit, then step out" } },
    { { A, "쫄 나오면 점사", "Focus the adds when they spawn" } },
    { { A, "발밑 파란 원: 맵 중앙에 깔기 (블랙홀 생성)", "Blue circle under you: drop it in the middle of the map (it makes a black hole)" },
      { A, "파란 구체 추적: 블랙홀로 유도, 터질 때 생존기", "Chasing blue orb: lead it into the black hole, use a defensive when it pops" },
      { A, "머리 위 파란 화살표: 넉백 뒤 연속 발사, 블랙홀이 대신 맞게 이동", "Blue arrow overhead: many shots after the knockback, move so the black hole takes them" } },
  },
},

don = {
  entry = {
    { A, "보스 3명: 비축광 > 겨울의 파수꾼 > 날로라크", "3 bosses in order: Hoardmonger, Sentinel of Winter, Nalorakk" },
  },
  bosses = {
    { { A, "녹색 작은 원은 터지기 전에 몸으로 먹기", "Eat the small green circles with your body before they pop" },
      { A, "독 중첩: 생존기 쓰고 적당히 먹거나 해제", "Poison stacks: use a defensive, eat only some, or dispel" } },
    { { I, "쫄 2마리 차단하며 빠르게 점사", "Kick and quickly kill the 2 adds" },
      { A, "쫄 죽은 자리 얼음 바닥: 넉백(영원의 겨울) 오면 그 위로", "Ice puddle where adds die: stand on it when the knockback (Eternal Winter) comes" },
      { A, "하얀 작은 원은 터지기 전에 몸으로 먹기", "Eat the small white circles before they pop" } },
    { { A, "발밑 큰 옥색 원: 외곽에 깔기 (약산개)", "Big teal circle under you: place it at the edge (spread a little)" },
      { T, "압도적인 맹공: 줄자라(아군 NPC) 뒤로 숨기", "Overwhelming assault: hide behind Zul'jara (friendly NPC)" },
      { A, "유령곰은 몸으로 막기 (줄자라에 닿으면 중첩 광역 피해)", "Block the ghost bears with your body (if they reach Zul'jara = stacking raid damage)" } },
  },
},

tbv = {
  entry = {
    { A, "보스 4명: 빛송이 삼위일체 > 이쿠즈 > 루이아 > 지케트", "4 bosses in order: Lightbloom Trinity, Ikuzz, Ruia, Ziekket" },
  },
  bosses = {
    { { A, "노란 광선이 켜지면 생존기 쓰고 꽃 앞을 몸으로 막아 꽃이 피지 않게", "When the yellow beams turn on: use a defensive and block the flowers with your body so they don't bloom" } },
    { { A, "뭉쳐 있다가 발구르기 4초 뒤 뿌리묶기: 뿌리 광딜", "Stay stacked; 4s after the stomp you get rooted: burst the roots" },
      { A, "추격 대상: 도망치며 보스가 바닥 뿌리를 밟게 유도", "Chase target: run so the boss steps on the roots" } },
    { { A, "노란 작은 원: 외곽에 깔고 회오리 피하기", "Small yellow circles: drop them at the edge and avoid the tornado" },
      { A, "브레스 대상: 이동하지 말고 혼자 맞기", "Breath target: do not move, take it alone" } },
    { { A, "쫄 6마리 광딜, 빛구슬이 보스에 닿기 전에 몸으로 먹기 (공격/치유 10% 중첩)", "AoE the 6 adds and block the light orbs before they reach the boss (stacking +10% damage/healing)" },
      { A, "집중된 빛줄기를 죽은 쫄에 맞히면 부활 안 함", "Hit the dead adds with the focused light beam so they don't revive" } },
  },
},

mr = {
  entry = {
    { A, "시작: 미니맵의 끄나풀 4명을 찾아 말 걸기", "Start: find the 4 informants on the minimap and talk to them" },
  },
  bosses = {
    { { A, "본체는 피해 감소: 냠냠이 체력 20%에 본체 피증 > 극딜", "Main body takes reduced damage: when the nom-nom hits 20% it takes more damage, burst it" },
      { A, "분신 광역: CC 걸면 사라짐", "Clones cause raid damage: CC them and they vanish" } },
    { { A, "레이저 조준되면 통 뒤로 숨기 (1인 1통)", "Targeted by lasers: hide behind a barrel (one barrel per player)" },
      { A, "불폭탄 대상이 통 옆에 가면 통이 사라짐", "A fire bomb target next to a barrel destroys it" },
      { A, "초록 물 쏟는 통은 없애기", "Destroy the barrels that spill green water" } },
    { { A, "던진 도끼가 광역 피해: 도끼 점사", "Thrown axes cause AoE: focus them down" } },
    { { A, "차원문 설치 후 도망 > 동심원: 바로 안 따라가고 쫄 전부 처치 후 차원문", "She places a portal and flees, then spreads rings: don't follow at once, kill all adds first, then take the portal" },
      { A, "쫄이 뭉쳐 생성되게 파티가 미리 뭉치기", "Stack the group beforehand so the adds spawn clumped" } },
  },
},


}

for k, v in pairs(dungeons) do ns.dungeons[k] = v end
for k, v in pairs(brief) do ns.brief[k] = v end
for i, k in ipairs({ "vsa", "don", "tbv", "mr" }) do table.insert(ns.order, i, k) end
