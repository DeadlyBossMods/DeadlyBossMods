if GetLocale() ~= "koKR" then return end

if not DBM_GUI_L then DBM_GUI_L = {} end
local L = DBM_GUI_L

L.MainFrame							= "Deadly Boss Mods" -- OPTIONAL
L.TranslationByPrefix				= "번역: "
L.TranslationBy 					= "Elnarfim"
L.Website							= "최신 소식/업데이트 정보는 MysticalOS를 팔로우하면 볼 수 있습니다. |cFF73C2FBhttps://allmylinks.com/mysticalos|r 보내주신 성원에 감사드립니다!"
L.WebsiteButton						= "웹사이트"

L.OTabRaids							= "공격대"--Just pve raids
L.OTabLairs							= "소굴"--Retail Only
L.OTabDungeons						= "던전"--Just dungeons
L.OTabWorld							= "필드 보스"--Since there are so many world mods, enough to get their own tab
L.OTabScenarios						= "시나리오"--Future use, will be used for scenarios and delves, likely after there are more than 2 mods (so probably 12.x or later)
L.OTabPlugins						= "기타"--Scenarios, PVP, Delves (11.x), Solo/Challenge content (torghast, mage tower, etc)
L.OTabOptions						= "핵심 설정"
L.OTabTools							= "도구"--Such as break timer button, durability checks, latency checks, keystone checks (in future)
L.OTabAbout							= "소개"
L.SearchMatch						= "%d개 발견"
L.SearchMatches						= "%d개 발견"

--Main Tab, Tools checks
L.Tools_LatencyCheck				= "지연시간 검사"
L.Tools_DurabilityCheck				= "내구도 검사"
L.Tools_KeystoneCheck				= "쐐기돌 확인"
L.Tools_GearCheck					= "장비 검사"
L.Tools_ConsumablesCheck			= "소모품 검사"

L.Tools_BreakTimer					= "휴식 타이머 시작"
L.Tools_PizzaTimer					= "일반 타이머 시작"

L.Tools_BrezArea					= "전투 부활 타이머"
L.Tools_ShowBrezFrame				= "보스전 및 신화+ 던전에서 남은 전투 부활 창을 표시합니다."
L.Tools_KeystoneArea				= "쐐기돌"
L.Tools_ShowKeystoneOnComplete		= "신화+가 완료되면 쐐기돌 창 자동 표시"
L.Tools_AddChallengeTeleports		= "평점 UI에 순간이동 주문 추가"
L.Tools_OverrideKeystoneSlash		= "쐐기돌 프레임 슬래시 명령어(/keystone, /keys, /key) 독점 사용\n(알림: 이 옵션을 체크하지 않으면 DBM은 다른 애드온보다 우선해서 명령어에 할당을 시도하지 않습니다. 그러나 다른 애드온 중에 해당 명령어를 사용하는 것이 없다면 DBM이 일단 등록은 해놓을 것입니다)"
L.Tools_ConsumablesArea				= "소모품 검사"
L.Tools_ShowConsumablesOnReadyCheck	= "전투 준비 확인이 시작되면 소모품 검사 프레임을 자동으로 표시"

L.Tools_Duration					= "지속시간"
L.Tools_Message						= "타이머 메시지"

L.TabCategory_CURRENT_SEASON		= "현재 시즌"
L.CurrentSeasonProfileInfo		= "현재 시즌은 서로 다른 확장팩 카테고리의 던전을 묶어 놓은 것으로, 각자 별도의 프로필을 가지고 있습니다. 던전 설정을 가져오기, 내보내기, 복사, 삭제 또는 초기화하려면 속해있는 확장팩 카테고리를 %s에서 선택하세요. 이 작업은 현재 시즌 던전뿐 아니라 해당 카테고리의 전체 모듈에 적용됩니다."
L.CurrentSeasonProfileCategories	= "포함되는 확장팩 카테고리:"
L.CurrentSeasonCoreProfileInfo		= "%s|1은;는; 핵심 프로필을 사용하며 %s > %s에서 관리합니다."
L.TabCategory_FOREVER				= "포에버"

L.TabCategory_OTHER					= "기타 모드"
L.TabCategory_AFFIXES				= "어픽스"

L.BossModLoaded 					= "%s 통계"
L.BossModLoad_now 					= [[보스 모드가 로딩되지 않았습니다.
해당 인스턴스에 진입하면 로딩됩니다.
아래 버튼을 클릭해서 모드를 직접 로딩할 수도 있습니다.]]

L.PosX								= "위치 X"
L.PosY								= "위치 Y"

L.MoveMe 							= "위치 이동"
L.Button_OK 						= "확인"
L.Button_Cancel 					= "취소"
L.Button_LoadMod 					= "애드온 로드"
L.Mod_Enabled						= "활성화: %s"
L.Mod_AutoRelease					= "자동 영혼 전환: %s"
L.Mod_AutoReleaseWipeOnly			= "전멸 시에만"
L.Mod_Reset							= "설정 기본값 로드"
L.Reset 							= "초기화"
L.Import							= "가져오기"
L.ButtonExportMod					= "모듈 내보내기"
L.ButtonImportMod					= "모듈 가져오기"
L.ModProfileImportFooter			= "이 보스나 전체 모듈의 프로필을 가져올 수 있습니다."
L.ModProfileExportFooter			= "이 보스의 설정만 내보냅니다."
L.AddonProfileImportFooter			= "전체 모듈 또는 단일 보스의 프로필을 가져올 수 있습니다."
L.AddonProfileExportFooter			= "전체 모듈 설정을 내보냅니다."
L.ModImportSuccess					= "%s의 설정을 가져왔습니다."
L.ModImportFailed				    = "%s의 설정을 가져오지 못했습니다. 데이터가 잘못/손상되었거나 지원되지 않는 형식일 수 있습니다."
L.ImportProfileFailed				= "프로필 문자열을 가져오지 못했습니다. 데이터가 잘못/손상되었거나 지원되지 않는 형식일 수 있습니다."
L.ImportProfileWrongType			= "이 가져오기 문자열은 다른 프로필 유형입니다."
L.ImportProfileWrongTypeCore		= "핵심 설정 프로필입니다. DBM 설정 > %s > %s에서 가져오세요."
L.ImportProfileWrongTypeInstance	= "모듈 프로필입니다. %s의 해당 모듈 통계 페이지에서 가져오세요."
L.ImportProfileWrongTypeBoss		= "보스 모듈 프로필입니다. 해당 보스의 모듈 설정 패널에서 가져오세요."
L.ImportProfileUnsupportedVersion	= "이 가져오기 문자열은 지원되지 않는 프로필 버전을 사용하고 있습니다."
L.ImportInstanceProfilePrompt		= "이 문자열에는 전체 모듈 설정을 포함하고 있습니다. 모든 모듈 설정을 가져올까요 아니면 %s의 설정만 가져올까요?"
L.ImportInstanceProfileAll			= "모든 모듈 설정 가져오기"
L.ImportInstanceProfileBoss			= "이 보스만"
L.ProfileImported					= "프로필을 가져왔습니다."
L.PartialProfileImported			= "%d/%d 모듈의 프로필을 가져왔으며, 없는 모듈은 변경하지 않았습니다."

L.Enable							= "활성화"
L.Disable							= "비활성화"

L.NoSound							= "없음"

L.IconsInUse						= "사용되는 공격대 징표:"

-- Tab: Boss Statistics
L.BossStatistics					= "보스 통계"
L.Statistic_Kills					= "승리:"
L.Statistic_Wipes					= "전멸:"
L.Statistic_Incompletes				= "미완료:"
L.Statistic_BestKill				= "최고 승리 기록:"
L.Statistic_BestClear			    = "최고 완료 기록:"
L.Statistic_BestRank				= "최고 등급:"--Maybe not get used, not sure yet, localize anyways

-- Tab: General Options
L.TabCategory_Options	 			= "일반 설정"
L.Area_BasicSetup					= "DBM 초기 설정 팁"
L.Area_ModulesForYou				= "나에게 맞는 DBM 모듈은 어떤게 있을까?"
L.Area_ProfilesSetup				= "DBM 프로필 사용법 가이드"
-- Panel: Core & GUI
L.Core_GUI 							= "핵심 모드와 GUI"
L.General 							= "일반 설정"
L.EnableMiniMapIcon					= "미니맵 버튼 표시"
L.EnableCompartmentIcon				= "애드온 모음 버튼에 표시"
L.UseSoundChannel					= "DBM 경고 효과음 재생 채널 선택"
L.UseMasterChannel					= "주 음량"
L.UseDialogChannel					= "대화"
L.UseSFXChannel						= "소리 (효과음)"
L.Latency_Text						= "동기화 신호를 보낼 최대 지연시간 설정"

L.Button_RangeFrame					= "거리 창 표시/숨기기"
L.Button_InfoFrame					= "정보 창 표시/숨기기"
L.Button_TestBars					= "테스트 바 시작"
L.Button_MoveBars					= "바 이동"
L.Button_ResetInfoRange				= "정보/거리 창 위치 초기화"
L.Button_ShowMidnightWizard			= "한밤 설정 마법사"

L.ModelOptions						= "3D 모델 뷰어 설정"
L.EnableModels						= "보스 설정에 3D 모델 사용"
L.ModelSoundOptions					= "모델 뷰어에서 사용할 효과음 설정"
L.ModelSoundShort					= "짧은 효과음"
L.ModelSoundLong					= "긴 효과음"

L.ResizeOptions			 			= "설정 창 크기 설정"
L.ResizeInfo						= "우측 하단 모서리를 클릭 후 드래그하면 설정 창 크기를 조절할 수 있습니다."
L.Button_ResetWindowSize			= "설정 창 크기 초기화"
L.Editbox_WindowWidth				= "설정 창 너비"
L.Editbox_WindowHeight				= "설정 창 높이"

L.UIGroupingOptions					= "UI 그룹 설정 (로드된 모듈 중 일부 변경 사항은 UI를 다시 불러와야 적용됩니다)"
L.ShowModOptionsInline				= "체크박스를 옵션 버튼 대신 각 보스 모듈 설정 항목 옆에 표시"
L.GroupOptionsExcludeIcon			= "주문 단위로 형성된 그룹에서 '공격대 징표' 설정 제외 (제외된 설정들은 '공격대 징표' 카테고리에 배치)"
L.GroupOptionsExcludePrivateAura	= "주문 단위로 형성된 그룹에서 '오라' 효과음 설정 제외 (제외된 설정들은 '오라' 카테고리에 배치)"
L.AutoExpandSpellGroups2			= "주문 단위로 그룹이 형성된 설정들을 자동으로 펼치기"
L.ShowWAKeys						= "보스 모드 활성 조건을 사용하는 WeakAuras 제작 지원을 위해 주문 이름 옆에 주문 키를 표시합니다."
L.RenameSpellButton					= "이름 변경"
L.RenameSpellHeader					= "%s 주문 이름 직접 설정"
L.GTFOAbilityTitle					= "바닥 스킬"
L.GTFOAbilityDescription				= "서 있으면 피해를 입히기 때문에 움직여야 하는 스킬입니다"
L.NoDescription						= "이 능력에 대한 설명이 없습니다"
L.CustomOptions						= "이 카테고리엔 주문이나 도감(journal) ID가 없는 능력이나 이벤트에 대한 사용자 정의 설정이 모여있습니다. 이 설정들은 WeakAuras 제작에 사용자 정의 ID를 사용하기 좋도록 모아놓은 것입니다."

--

-- Panel: Common Trash
L.GenericTrashForeverDungeonDescription = "일반 주문 시전 경고이며 기본적으로 모든 레벨의 던전 일반몹에서 활성화됩니다. 보스 경고에는 활성화된 보스 모듈이 필요하며 일반 경고가 명백히 등록되어 있어야 합니다. 던전과 공격대 설정은 개별적이며 따로 핵심 설정 프로필에 저장됩니다. 일반 경고 효과음을 사용합니다. 내가 선택한 대상에는 경고 도배 방지가 적용되지 않습니다."
L.GenericTrashForeverRaidDescription	= "일반 주문 시전 경고이며 기본적으로 모든 레벨의 공격대 일반몹에서 활성화됩니다. 보스 경고에는 활성화된 보스 모듈이 필요하며 일반 경고가 명백히 등록되어 있어야 합니다. 던전과 공격대 설정은 개별적이며 따로 핵심 설정 프로필에 저장됩니다. 일반 경고 효과음을 사용합니다. 내가 선택한 대상에는 경고 도배 방지가 적용되지 않습니다."
L.GenericTrashForeverEnabled		= "모든 던전에서 활성화"
L.GenericTrashForeverRaids			= "모든 공격대에서 활성화"
L.GenericTrashStandardCast			= "일반몹 시전"
L.GenericTrashElite					= "정예몹 시전"
L.GenericTrashEliteFilter			= "정예몹"
L.GenericTrashStandardMobs			= "일반몹"
L.GenericTrashBossTargetNote		= "보스 레벨의 적(-1)은 필터, 소리 및 경고 도배 방지에서 내 대상처럼 취급됩니다. 비활성화된 분류에도 일괄 적용됩니다."
L.GenericTrashTitle					= "일반몹 공통"
L.GenericTrashDelveTitle			= "구렁"
L.GenericTrashDungeonDescription	= "던전 일반몹 경고로 보스 경고엔 활성화된 보스 모듈이 필요하며 일반 경고가 명백히 등록되어 있어야 합니다. 본섭에선 나보다 3이하부터 2이상 레벨의 적 또는 보스 레벨이 해당됩니다. 일반 등급은 -3부터 0까지, 부관은 +1/+2, 보스 레벨은 (-1)입니다. 던전 설정은 독립되어 있으며 핵심 설정 프로필에 저장됩니다. 일반 경고 효과음을 사용합니다. 내가 선택한 대상에는 경고 도배 방지가 적용되지 않습니다."
L.GenericTrashRaidDescription		= "공격대 일반몹 경고로 보스 경고엔 활성화된 보스 모듈이 필요하며 일반 경고가 명백히 등록되어 있어야 합니다. 본섭에선 나보다 3이하부터 2이상 레벨의 적 또는 보스 레벨이 해당됩니다. 조건에 맞는 모든 적은 일반 등급 설정을 사용합니다. 공격대 설정은 독립되어 있으며 핵심 설정 프로필에 저장됩니다. 일반 경고 효과음을 사용합니다. 내가 선택한 대상에는 경고 도배 방지가 적용되지 않습니다."
L.GenericTrashDelveDescription		= "구렁 일반몹 경고로 보스 경고엔 활성화된 보스 모듈이 필요하며 일반 경고가 명백히 등록되어 있어야 합니다. 나보다 3이하부터 2이상 레벨의 적 또는 보스 레벨이 해당됩니다. 일반 등급은 -3부터 0까지, 부관은 +1/+2, 보스 레벨은 (-1)입니다. 구렁 설정은 독립되어 있으며 핵심 설정 프로필에 저장됩니다. 일반 경고 효과음을 사용합니다. 내가 선택한 대상에는 경고 도배 방지가 적용되지 않습니다."
L.GenericTrashRaidCast				= "적 시전"
L.GenericTrashRaidFilter				= "몹"
L.GenericTrashEnabled				= "공통 일반몹 경고 활성화"
L.GenericTrashAllDungeons			= "모든 던전에서도 활성화 (모든 난이도)"
L.GenericTrashDelves					= "구렁에서 활성화"
L.GenericTrashRaids					= "모든 공격대에서 활성화 (모든 난이도)"
L.GenericTrashCast					= "일반몹 시전"
L.GenericTrashLieutenant			= "부관 시전"
L.GenericTrashChannel				= "적 정신 집중"
L.GenericTrashShowTargets			= "주문 대상 표시"
L.GenericTrashStandardFilter		= "일반몹"
L.GenericTrashLieutenantFilter		= "부관"
L.GenericTrashNonEliteFilter			= "비정예 몹"
L.GenericTrashFilterOff				= "끄기"
L.GenericTrashFilterTarget			= "내 대상만"
L.GenericTrashFilterAll				= "모든 유닛: 메시지와 효과음"
L.GenericTrashFilterSoundsTarget	= "모든 유닛: 메시지 / 내 대상만: 효과음"
L.GenericTrashThrottleType			= "경고 도배 방지"
L.GenericTrashThrottleBoth			= "메시지와 효과음"
L.GenericTrashThrottleSounds		= "효과음만"
L.GenericTrashThrottleDuration		= "도배 방지 시간 (초)"

-- Panel: Auto Logging
L.Panel_AutoLogging					= "자동 기록"

--Auto Logging: Logging toggles/types
L.Area_AutoLogging					= "자동 전투 기록 켜기/끄기"
L.AutologBosses						= "블리자드 전투 로그를 사용해 선택한 콘텐트를 자동으로 기록"
L.AdvancedAutologBosses				= "Transcriptor를 사용해 선택한 콘텐트를 자동으로 기록"
--Auto Logging: Global filter Options
L.Area_AutoLoggingFilters			= "자동 기록 필터"
L.RecordOnlyBosses					= "일반몹 기록 안함 (보스만 기록합니다. 보스전 시작 물약과 ENCOUNTER_START 이벤트를 기록하고 싶으면 '/dbm pull' 명령어를 사용하세요)"
L.DoNotLogLFG						= "던전 찾기와 공격대 찾기 기록 안함 (대기열 등록 콘텐트)"
--Auto Logging: Recorded Content types
L.Area_AutoLoggingContent			= "자동으로 기록할 콘텐트"
L.LogCurrentMythicRaids				= "현재 확장팩 (리믹스 포함) 신화 공격대"--Retail Only
L.LogCurrentRaids					= "현재 확장팩 (리믹스 포함) 비 신화 공격대 (영웅, 일반 그리고 던전 찾기와 공찾 기록 안함 옵션이 꺼져있을 경우엔 공찾까지)"
L.LogTWRaids						= "시간여행 및 크로미의 시간 공격대 (리믹스 제외)"--Retail Only
L.LogTrivialRaids					= "낭만 공격대 (이전 확장팩)"
L.LogCurrentMPlus					= "현재 확장팩 (리믹스 포함) 신화+ 던전"--Retail Only
L.LogCurrentMythicZero				= "현재 확장팩 (리믹스 포함) 신화 0단 던전"--Retail Only
L.LogTWDungeons						= "시간여행 또는 크로미의 시간 던전 (리믹스 제외)"--Retail Only
L.LogCurrentHeroic					= "현재 확장팩 영웅 던전 (참고: 던전 찾기를 통해 영던을 돌면서 로그를 기록하고 싶다면 던전 찾기 기록 안함 옵션을 끄세요)"
L.LogDelves							= "현재 레벨 구렁"--Retail Only
L.LogChallenges						= "현재 레벨 특수한 도전 (토르가스트, 환영, 마법사 탑 등)"--Retail Only

-- Panel: Extra Features
L.Panel_ExtraFeatures				= "기타 기능"

L.Area_SoundAlerts					= "효과음/점멸 알림 설정"
L.LFDEnhance						= "역할 확인 및 전장/공격대 찾기가 열릴 때 전투 준비 효과음 재생(주 오디오 또는 대화 채널) 및 작업 표시줄 아이콘 점멸 (참고: 소리 채널이 꺼져있어도 작동하며, 다른 때보다 더 크게 들립니다)"
L.WorldBossNearAlert				= "근처에서 필드 보스 전투가 시작된 경우 전투 준비 효과음 재생 및 작업 표시줄 아이콘 점멸"
L.RLReadyCheckSound					= "전투 준비 효과음을 주 오디오나 대화 채널을 통해 재생하고 작업 표시줄 아이콘 점멸"
L.AutoReplySound					= "DBM 자동 응답 귓속말을 받을 때 경고음 재생 및 작업 표시줄 아이콘 점멸"

L.Area_CombatAlerts					= "전투 경고 설정"
L.Area_CombatAlertsRetail			= "전투 경고 설정 (필드 전용)"
L.AFKHealthWarning					= "자리 비움 상태 도중 생명력이 깎이면 경고음 재생 및 작업 표시줄 아이콘 점멸 (생명력 기준 무제한)"
L.AFKCombatWarning					= "자리 비움 상태에서 전투에 돌입하면 경고음 재생 및 작업 표시줄 아이콘 점멸 (제한된 콘텐츠 제외)"
L.HealthWarningLow					= "자리 비움 상태 도중 생명력이 깎이면 경고음 재생 및 작업 표시줄 아이콘 점멸 (35퍼센트 미만일 때)"
L.EnteringCombatAlert				= "전투에 돌입했을 때 경고음 재생 및 작업 표시줄 아이콘 점멸"
L.LeavingCombatAlert				= "전투가 끝났을 때 경고음 재생"
--
L.TimerGeneral 						= "타이머 설정"
L.SKT_Enabled						= "가능할 경우 현재 전투의 최고 승리 기록 타이머 표시"
L.ShowRespawn						= "전멸 후 보스 재생성 타이머 표시"
L.ShowQueuePop						= "입장 수락 남은 시간 타이머 표시 (공격대 찾기,전장 등)"
L.ShowBerserkWarnings				= "$spell:26662 타이머가 10/5/3/1분 30/10초 남았을 때 알림"
--
L.Area_3rdParty						= "써드파티 애드온 설정"
L.AnnounceConsumables				= "전투 시작시 소모품 검사 알림"
L.Area_Invite						= "초대 설정"
L.AutoAcceptFriendInvite			= "친구의 파티/공격대 초대 자동 수락"
L.AutoAcceptGuildInvite				= "길드원의 파티/공격대 초대 자동 수락"
L.Area_Advanced						= "고급 설정"
L.FakeBW							= "DBM 대신 BigWigs 사용자로 위장하기 (BigWigs 사용을 강제하는 공격대에서 유용)"
--
L.Area_Tooltip						= "툴팁 통합"



-- Panel: Profiles
L.Panel_Profile						= "프로필"
L.Area_CreateProfile				= "DBM Core 프로필 생성"
L.EnterProfileName					= "프로필 이름 입력"
L.CreateProfile						= "기본 설정값으로 새 프로필 생성"
L.Area_ApplyProfile					= "DBM Core 설정을 적용할 활성 프로필 설정"
L.SelectProfileToApply				= "적용할 프로필 선택"
L.Area_CopyProfile					= "DBM Core 설정 프로필 복사"
L.SelectProfileToCopy				= "복사할 프로필 선택"
L.Area_DeleteProfile				= "DBM Core 설정 프로필 삭제"
L.SelectProfileToDelete				= "삭제할 프로필 선택"
L.Area_DualProfile					= "보스 모드 프로필 설정"
L.DualProfile						= "전문화마다 다른 보스 모드 설정을 사용합니다. (보스 모드 프로필 관리는 로딩된 보스 모드의 통계 화면에서 이루어집니다)"

L.Area_ModProfile					= "다른 캐릭터/전문화의 설정 복사/삭제"
L.ModAllReset						= "이 모드의 모든 설정 초기화"
L.ModAllStatReset					= "이 모드의 모든 통계 초기화"
L.ModAllResetConfirm				= "%s의 모든 설정을 초기화할까요?"
L.ModAllStatResetConfirm			= "%s의 모든 통계를 초기화할까요?"
L.ModProfileDeleteConfirm			= "모듈 프로필 %s|1을;를; 삭제할까요?"
L.SelectModProfileCopy				= "전체 설정 복사"
L.SelectModProfileCopySound			= "음성 설정만 복사"
L.SelectModProfileCopyNote			= "메모 설정만 복사"
L.SelectModProfileDelete			= "모드 설정 삭제"

L.Area_ImportExportProfile			= "프로필 가져오기/내보내기"
L.ImportExportInfo					= "가져오기를 하면 현재 프로필 설정에 덮어씌우게 되니 주의하세요."
L.ButtonImportProfile				= "프로필 가져오기"
L.ButtonExportProfile				= "프로필 내보내기"
L.Area_ImportExportSpellRenames			= "변경된 주문 이름 가져오기/내보내기"
L.ImportExportSpellRenamesInfo			= "가져오기를 하면 현재 변경된 주문 이름을 덮어쓰게 되니 사용에 주의하세요."
L.ButtonImportSpellRenames				= "변경된 주문 이름 가져오기"
L.ButtonExportSpellRenames				= "변경된 주문 이름 내보내기"
L.ExportSpellRenamesFailed				= "변경된 주문 이름 문자열을 내보내지 못했습니다. 데이터가 잘못/손상되었거나 지원되지 않는 형식일 수 있습니다."
L.ImportSpellRenamesFailed				= "변경된 주문 이름 문자열을 가져오지 못했습니다. 데이터가 잘못/손상되었거나 지원되지 않는 형식일 수 있습니다."
L.ImportSpellRenamesWrongType			= "변경된 주문 이름 문자열을 가져오지 못했습니다. 이 내보내기 유형은 변경된 주문 이름의 것이 아닙니다."
L.ImportSpellRenamesUnsupportedVersion		= "변경된 주문 이름 문자열을 가져오지 못했습니다. 이 내보내기 버전은 지원되지 않습니다."
L.SpellRenamesImported					= "변경된 주문 이름을 가져왔습니다."

L.ImportErrorOn						= "프로필 설정에 빠져있는 사용자 지정 효과음: %s"
L.ImportVoiceMissing				= "보이스팩 없음: %s"
L.ImportLegacyProfileFailed			= "이 프로필은 구형 내보내기 형식을 사용하고 있어서 가져올 수 없습니다. 최근 DBM 버전에서 신형 내보내기를 가져오거나 다른 프로필을 사용하세요."
L.ImportProfileFreshExport			= "구형 프로필인 경우 최근 DBM 버전에서 신형 내보내기를 가져오거나 다른 프로필을 사용하세요."

-- Tab: Alerts
L.TabCategory_Alerts	 			= "경고"
L.Area_SpecAnnounceConfig			= "특수 경고 외형과 효과음 설정 가이드"
L.Area_SpecAnnounceNotes			= "특수 경고 메모 기능 가이드"
L.Area_VoicePackInfo				= "DBM 음성팩 정보"

-- Panel: Raidwarning
L.Tab_RaidWarning 					= "알림"
L.RaidWarning_Header				= "알림 설정"
L.RaidWarnColors 					= "알림 색상"
L.RaidWarnColor_1 					= "색상 1"
L.RaidWarnColor_2 					= "색상 2"
L.RaidWarnColor_3		 			= "색상 3"
L.RaidWarnColor_4 					= "색상 4"
L.RaidWarnColor 					= "색상"--Only one used in midnight
L.InfoRaidWarning					= [[레이드 경고 프레임의 위치와 색상을 설정할 수 있습니다.
본 프레임은 "플레이어 X가 Y에 걸렸습니다"와 같은 메시지를 표시하는데 사용됩니다.]]
L.ColorResetted 					= "이 영역의 색상 설정을 초기화 합니다."
L.ShowWarningsInChat 				= "대화창에서 알림 보기"
L.WarningIconLeft 					= "왼쪽에 아이콘 표시"
L.WarningIconRight 					= "오른쪽에 아이콘 표시"
L.WarningIconChat 					= "대화창에 아이콘 표시"
L.WarningAlphabetical				= "이름 순으로 정렬"
L.Warn_Duration						= "알림 지속시간"
L.None								= "없음"
L.Random							= "무작위"
L.Outline							= "외곽선"
L.ThickOutline						= "두꺼운 외곽선"
L.Monochrome						= "모노크롬"
L.Slug							= "Slug"
L.RaidWarnSound						= "레이드 알림에 효과음 재생"
L.AnnouncementMidnightNotice		= "이 패널엔 블리자드에서 '하급'으로 분류한 경고들의 설정이 있습니다"

-- Panel: Spec Warn Frame
L.Panel_SpecWarnFrame				= "특수 알림"
L.Area_SpecWarn						= "특수 알림 설정"
L.ShowSWarningsInChat 				= "대화창에 특수 알림 보기"
L.SWarnNameInNote					= "경고 메모에 내 이름이 있으면 5번 세트 사용 (일반 경고엔 소리만 적용)"
L.SpecialWarningIcon				= "특수 알림에 아이콘 사용"
L.ShortTextSpellname				= "알림 텍스트에 변경한 주문 이름 사용"
L.SpecWarn_FlashFrameRepeat			= "점멸회 반복"
L.SpecWarn_Flash					= "화면 점멸"
L.SpecWarn_Vibrate					= "컨트롤러 진동"
L.SpecWarn_FlashRepeat				= "점멸 효과 반복"
L.SpecWarn_FlashColor				= "점멸 색상 %d"
L.SpecWarn_FlashDur					= "점멸 지속시간"
L.SpecWarn_FlashAlpha				= "점멸 투명도"
L.SpecWarn_DemoButton				= "예제 보기"
L.SpecWarn_ResetMe					= "기본값으로 초기화"
L.SpecialWarnSoundOption			= "기본 효과음 설정"
--PreMidnight
L.SpecialWarnHeader1				= "SA 1: 당신이 뭔가 걸렸거나 취해야 할 행동에 대한 보통 수준 알림 설정 세트"
L.SpecialWarnHeader2				= "SA 2: 공격대 전체에 해당되는 보통 수준 알림 설정 세트"
L.SpecialWarnHeader3				= "SA 3: 최우선 알림 설정 세트"
L.SpecialWarnHeader4				= "SA 4: 최우선 도망 특수 알림 설정 세트"
L.SpecialWarnHeader5				= "SA 5: 메모에 내 이름이 있을 때 알림 설정 세트 (하드코드 모드 전용)"
--Post Midnight
L.SpecialWarnHeaderMedium			= "SA 1: 블리자드에서 '중간' 등급으로 분류한 스킬 알림"
L.SpecialWarnHeaderCritical			= "SA 2: 블리자드에서 '치명적' 등급으로 분류한 스킬 알림"

-- Panel: Debuff Auras Frame
--Note, SpamBlockNoPrivateAuraSound reused here
L.Panel_PrivateAuras				= "디버프 오라"
L.Area_PersonalPrivateAuras			= "내 디버프 오라 설정"
L.EnablePersonalPrivateAuraIcons	= "화면에 내 디버프 오라 아이콘 표시"--checkbox
L.AlwaysShowPlayerAuras				= "인스턴스 밖에서도 오라 프레임 표시"--checkbox
L.AuraMaxDuration					= "추적할 오라의 최대 지속시간"
L.SetPAGrowDirection				= "확장 방향"--Dropdown
L.SetPAIconScale					= "아이콘 크기"--Slider, Reused for personal and tank
L.SetPAMaxIcons						= "최대 아이콘 수"--Slider, Reused for personal and tank
L.SetPAIconSpacing					= "아이콘 간격"--Slider, Reused for personal and tank
L.HidePATooltip						= "주문 툴팁 끄기"--checkbox
L.HidePABorder						= "테두리 끄기"--checkbox
L.OnlyBossOrRoleAuras				= "보스/역할 오라만 표시 (블리자드가 선별한 것으로 중요한 오라가 전부 표시되지는 않습니다)"
L.HideOnPartyFramesFilter			= "블리자드 내장 파티 프레임에서 숨겨짐 필터 사용 (중요한 오라가 숨겨질 수 있음)"
L.Area_TankPrivateAuras				= "다른 탱커 디버프 오라 설정"
L.EnableTankPrivateAuraIcons		= "나를 제외한 1번 탱커의 오라 아이콘 표시"--checkbox
L.CoTankVisibility					= "다른 탱커 표시 조건:"
L.CoTankVisibilityAuto				= "탱커 전문화일 때"
L.CoTankVisibilityAlways				= "항상"
L.CoTankVisibilityNever				= "안 함"
L.ShowSecondCoTank					= "나를 제외한 2번 탱커의 오라 아이콘 표시"--checkbox
L.CoTankUseHealerInFiveMan			= "5인 던전에선 2번 탱커 대신 힐러를 자동으로 추적"
L.CoTankShowPlayerName					= "추적된 플레이어 이름 표시"
L.CoTankNameFontSize					= "추적된 플레이어 이름 글꼴 크기"
L.CoTankNameXOffset					= "추적된 플레이어 이름 X 위치 조정"
L.CoTankNameYOffset					= "추적된 플레이어 이름 Y 위치 조정"
L.CoTankSlot1Player					= "1번 다른 탱커 슬롯의 플레이어"
L.CoTankSlot2Player					= "2번 다른 탱커 슬롯의 플레이어"
L.CoTankAutomatic					= "자동"
L.RIGHT								= "오른쪽"
L.LEFT								= "왼쪽"
L.UP								= "위쪽"
L.DOWN								= "아래쪽"
L.CENTER_HORIZONTAL					= "가로 중앙"
L.CENTER_VERTICAL					= "세로 중앙"

-- Panel: Generalwarnings
L.Tab_GeneralMessages 				= "대화창 메시지"
L.SelectChatFrameArea				= "대화창 설정"
L.SelectChatFrameButton				= "대화창 선택"
L.SelectChatFrameInfoIdle			= "%s에 메시지가 표시됩니다."
L.SelectChatFrameDefaultName		= "기본 대화창"
L.SelectChatFrameInfoDone			= "이 대화창에 메시지가 표시됩니다."
L.SelectChatFrameInfoSelect			= "대화창을 클릭해서 선택합니다."
L.SelectChatFrameInfoSelectNow		= "클릭해서 %s|1을;를; 선택하세요."
L.CoreMessages						= "기본 메시지 설정"
L.ShowPizzaMessage 					= "대화창에 전송받은 타이머 표시"
L.ShowAllVersions	 				= "버전 검사시 대화창에 모든 파티/공격대원의 보스 모드 버전을 표시합니다. (설정을 꺼도 구버전/신버전으로 간략하게 표시됨)"
L.ShowReminders						= "하위 모드 없음, 하위 모드 비활성화, 하위 모드 핫픽스, 하위 모드 구버전에 알림 메시지를 표시합니다. 조용함 모드에서도 활성화됩니다"

L.CombatMessages					= "전투 메시지 설정"
L.ShowEngageMessage 				= "대화창에 전투 시작 메시지 표시"
L.ShowDefeatMessage 				= "대화창에 처치/전멸 메시지 표시"
L.ShowGuildMessages 				= "대화창에 길드 레이드 전투 시작/보스 처치/전멸 메시지 표시"
L.ShowGuildMessagesPlus				= "길드팟 신화+ 전투 시작/보스 처치/전멸 메시지도 표시 (길드 레이드 옵션 체크 필요)"

L.Area_ChatAlerts					= "기타 알림 설정"
L.AutoSetRole						= "내 그룹 역할 자동 설정"
L.AutoSetRoleNote					= "DBM이 내 전문화에 맞는 역할을 잘못 감지하는 경우가 아니라면 이 옵션을 켜놓으세요. 자동으로 설정된 역할을 다른 애드온이 확인해서 일관된 결정을 내릴 수 있기 때문입니다."
L.GroupRoleSettings					= "그룹 역할 설정"
L.RoleSpecAlert						= "공격대에 들어왔을 때 현재 전문화와 설정된 전리품 전문화가 맞지 않으면 알림 메시지 표시"
L.CheckGear							= "풀링 타이머가 나오면 착용 장비 알림 메시지 표시 (착용 아이템 레벨이 소지한 아이템 레벨보다 40 이상 낮거나 주무기가 없을 경우)"
L.WorldBossAlert					= "같은 서버의 길드원이나 친구가 필드 보스 전투를 시작하면 알림 메시지 표시 (전송자가 연합 서버에 있다면 부정확합니다)"
L.WorldBuffAlert					= "내 서버에서 월드 버프 NPC 대사가 시작되면 알림 메시지 표시"
L.RaidDiffChangedAlert				= "공격대 난이도가 바뀌면 알림 메시지 표시"
L.RaidDiffChangedRaidOnly			= "공격대 그룹일 때만 공격대 난이도 변경 알림 표시 (주의: 공격대로 전환되기 전 파티 상태에선 난이도 알림이 되지 않습니다)"
L.DungeonDiffChangedAlert			= "던전 난이도가 바뀌면 알림 메시지 표시"

L.Area_BugAlerts					= "버그 제보 알림 설정"
L.BadTimerAlert						= "DBM이 최소 1초 이상 맞지 않는 불량 타이머를 감지했을 때 대화창에 메시지 표시"

-- Panel: Spoken Alerts Frame
L.Panel_SpokenAlerts				= "초읽기 및 음성팩"
L.Area_VoiceSelection				= "음성 선택"
L.CountdownVoice					= "1순위 초읽기 음성 설정"
L.CountdownVoice2					= "2순위 초읽기 음성 설정"
L.CountdownVoice3					= "3순위 초읽기 음성 설정"
L.PullVoice							= "풀링 타이머 음성 설정"
L.VoicePackChoice					= "음성 경고에 쓸 음성팩 설정"
L.CountdownStartTime				= "블리자드 기본 타이머 초읽기 시작 시간 설정"
L.CountStart						= "%d초 전"
L.MissingVoicePack					= "음성팩 찾을 수 없음 (%s)"
L.Area_CountdownOptions				= "초읽기 설정"
L.Area_VoicePackReplace				= "음성팩으로 교체 설정 (사용시 음성팩의 효과음이 출력되며 기본 효과음을 대체)"
L.VPReplaceNote						= "알아두기: 음성팩은 당신이 직접 지정한 경고 효과음을 절대 변경하거나 삭제하지 않습니다.\n이 경우 음성팩으로 교체되는 효과음들은 출력되지 않을 것입니다."
L.ReplacesAnnounce					= "알림 효과음 바꾸기 (참고: 페이즈 변경과 쫄 등장 말고는 음성팩을 사용하는 효과음이 몇 안됩니다)"
L.ReplacesSADefault					= "기본 특수 알림 효과음 바꾸기 (사용자가 직접 지정한 효과음은 절대 바뀌지 않습니다)"
L.Area_VoicePackAdvOptions			= "음성팩 고급 설정"
L.Area_VoiceOverrides				= "음성 재설정"
L.GTFOOverrideEnabled				= "GTFO 경고 효과음과 음성을 다시 설정합니다"
L.GTFOOverrideSound					= "GTFO 효과음 재설정"
L.VoiceOverrideSounds				= "효과음"
L.VoiceOverrideVoicePack				= "음성팩"
L.VoiceOverrideNoVoicePack			= "선택했거나 활성화된 음성팩이 없습니다"
L.VoiceOverrideUnavailable			= "%s (사용 불가)"
L.VoiceOverrideNote					= "개별 경고의 사용자 지정 효과음과 없음 설정이 우선 적용됩니다. 사용할 수 없는 음성 파일엔 일반 경고 오디오 파일을 사용합니다."
L.Area_VPLearnMore					= "음성팩에 대한 정보 및 관련 설정 사용법 알아보기"
L.VPLearnMore						= "|cFF73C2FBhttps://github.com/DeadlyBossMods/DBM-Retail/wiki/%5BGuide%5D-DBM-&-Voicepacks#2022-update|r" -- OPTIONAL
L.Area_BrowseOtherVP				= "Curse에 올라와있는 다른 음성팩 보기"
L.BrowseOtherVPs					= "|cFF73C2FBhttps://www.curseforge.com/wow/addons/search?search=dbm+voice|r" -- OPTIONAL
L.Area_BrowseOtherCT				= "Curse에 올라와있는 카운트다운 팩 보기"
L.BrowseOtherCTs					= "|cFF73C2FBhttps://www.curseforge.com/wow/addons/search?search=dbm+count+pack|r" -- OPTIONAL

-- Panel: Event Sounds
L.Panel_EventSounds					= "이벤트 효과음 (승리, 전멸, 기타)"
L.Area_SoundSelection				= "승리, 전멸, 풀링, 배경음악에 사용할 효과음 선택"
L.EventVictorySound					= "보스를 잡았을 때 재생할 효과음 설정"
L.EventWipeSound					= "전멸했을 때 재생할 효과음 설정"
L.EventEngagePT						= "풀링 타이머 시작시 재생할 효과음 설정"
L.EventEngageSound					= "보스 전투 시작시 재생할 효과음 설정"
L.EventDungeonMusic					= "던전/레이드에서 재생할 배경음 설정"
L.EventEngageMusic					= "보스 전투 도중 재생할 배경음 설정"
L.Area_EventSoundsExtras			= "이벤트 효과음 설정"
L.EventMusicCombined				= "던전과 보스 전투 배경음에 모든 음악 사용 (변경사항을 적용하려면 UI 리로드 필요)"
L.DisableBuiltInMusic				= "내장 이벤트 효과음과 음악을 사용하지 않고 써드파티 음악팩만 로드"
L.EventMusicRandomNext				= "'무작위'를 선택하면 이전 곡이 끝난 후 새 곡을 재생합니다. 재생 시간이 제공된 음악만 선택됩니다."
L.Area_EventSoundsFilters			= "이벤트 효과음 필터 적용 조건"
L.EventFilterDungMythicMusic		= "신화/신화+ 난이도에선 던전 배경음을 재생하지 않음"
L.EventFilterMythicMusic			= "신화/신화+ 난이도에선 보스 전투 배경음을 재생하지 않음"

-- Tab: Timers
L.TabCategory_Timers				= "타이머 바"
L.Area_ColorBytype					= "속성별 바 색상 가이드"
-- Panel: Color by Type
L.Panel_ColorByType	 				= "바 색상"
L.AreaTitle_BarColors				= "일반 바 색상 (기본값은 스킬 속성마다 지정)"
L.AreaTitle_ImpBarColors			= "중요 바 색상 (사용자가 중요로 설정한 바)"
L.BarTexture						= "바 텍스처"
L.BarStyle							= "바 작동 방식"
L.BarDBM							= "Classic (처음 생긴 바가 확대 표시될 위치로 스르륵 이동)"
L.BarSimple							= "Simple (처음 바는 사라지고 큰 바가 새로 생성)"
L.BarStartColor						= "시작 색상"
L.BarEndColor 						= "종료 색상"
L.Bar_Height						= "바 높이"
L.Slider_BarOffSetX 				= "가로 간격"
L.Slider_BarOffSetY 				= "세로 간격"
L.Slider_BarWidth 					= "바 너비"
L.Slider_BarScale 					= "바 크기"
L.BarSaturation						= "작은 바 채도 (커다란 바 사용시 비활성)"
L.BarBackgroundColor				= "배경색"
L.BarBackgroundOpacity				= "배경 투명도"
L.EnableBarBorder					= "타이머 바 테두리 켜기"
L.BarBorderSize						= "테두리 크기"
L.BarBorderColor					= "테두리 색상"
L.Slider_TextOffSetX				= "텍스트 X 위치 조정"
L.Slider_TextOffSetY				= "텍스트 Y 위치 조정"
L.MidnightNote						= "참고: 한밤에서 API가 제한되기 때문에 DBM이 시작과 종료의 다른 색상을 지원할 수 없으며 시작 색상만 사용됩니다."

--Types
L.BarStartColorAdd					= "시작 색상 1 (쫄)"
L.BarEndColorAdd					= "종료 색상 1 (쫄)"
L.BarStartColorAOE					= "시작 색상 2 (광역 피해)"
L.BarEndColorAOE					= "종료 색상 2 (광역 피해)"
L.BarStartColorDebuff				= "시작 색상 3 (대상)"
L.BarEndColorDebuff					= "종료 색상 3 (대상)"
L.BarStartColorInterrupt			= "시작 색상 4 (차단)"
L.BarEndColorInterrupt				= "종료 색상 4 (차단)"
L.BarStartColorRole					= "시작 색상 5 (역할)"
L.BarEndColorRole					= "종료 색상 5 (역할)"
L.BarStartColorPhase				= "시작 색상 6 (단계)"
L.BarEndColorPhase					= "종료 색상 6 (단계)"
L.BarStartColorUI					= "시작 색상 7 (중요)"
L.BarEndColorUI						= "종료 색상 7 (중요)"
L.BarStartColorI2					= "시작 색상 8 (중요)"
L.BarEndColorI2						= "종료 색상 8 (중요)"
--Type 7 options
L.Bar7Header						= "중요 바 설정"
L.Bar7ForceLarge					= "항상 커다란 바 사용"
L.Bar7CustomInline					= "바 안쪽에 사용자 지정 '!' 아이콘 사용"
--Timer Example Texts
L.CBTGeneric						= "일반"
L.CBTAdd							= "쫄 등장"
L.CBTAOE							= "광역 주문"
L.CBTTargeted						= "대상 지정 주문"
L.CBTInterrupt						= "차단 가능 주문"
L.CBTRole							= "특정 역할 전용 주문"
L.CBTPhase							= "페이즈 변경"
L.CBTImportant						= "사용자 지정 중요 주문"
--Dropdown Options
--Special Announce Dropdowns
L.SAOne								= "음성팩 / 없으면 SA 1"
L.SATwo								= "음성팩 / 없으면 SA 2"
L.SAThree							= "음성팩 / 없으면 SA 3"
L.SAFour							= "음성팩 / 없으면 SA 4"
L.PrivateAuraSoundCombatLockdown		= "전투 중에는 프라이빗 오라 효과음을 바꿀 수 없습니다."
--Timer Dropdowns
L.ColorDropGeneric					= "일반 (미분류)"
L.ColorDrop1						= "색상 1 (쫄)"
L.ColorDrop2						= "색상 2 (광역스킬)"
L.ColorDrop3						= "색상 3 (대상 지정)"
L.ColorDrop4						= "색상 4 (차단)"
L.ColorDrop5						= "색상 5 (역할 기반)"
L.ColorDrop6						= "색상 6 (공략 단계)"
L.CDDImportant1						= "중요 1 (강조 1)"
L.CDDImportant2						= "중요 2 (강조 2)"
--Countdown Dropdowns
L.CVoiceOne							= "전역 초읽기 1"
L.CVoiceTwo							= "전역 초읽기 2"
L.CVoiceThree						= "전역 초읽기 3"

-- Panel: Bar Appearance
L.Panel_Appearance	 				= "바 외형"
L.Panel_Behavior	 				= "바 작동 방식"
L.Panel_TextTimers					= "텍스트 타이머"
L.Area_TextTimers					= "곧 종료될 타이머 텍스트 (하드코딩된 DBM 바 데이터를 사용하기 때문에 바가 보이지 않아도 표시됨)"
L.TextTimersEnable					= "종료 직전에 타이머 텍스트 표시 (기본값은 꺼져 있음)"
L.TextTimersThreshold				= "남은 시간 표시 시점 (초)"
L.TextTimersMaxLines				= "최대 줄 수"
L.TextTimersMaxNameLength			= "최대 이름 길이 (0: 무제한)"
L.TextTimersFontSize				= "텍스트 크기"
L.TextTimersUrgentThreshold			= "아래 시간보다 낮으면 긴급으로 표시 (0: 끔)"
L.TextTimersUrgentColor				= "긴급 표시 색상"
L.TextTimersIcon					= "스킬 아이콘 표시"
L.TextTimersInheritBarColor			= "타이머 바의 시작과 종료 색상 가져오기"
L.TextTimersIconPosition			= "아이콘 위치"
L.TextTimersIconBoth				= "양쪽 면 모두 아이콘 배치"
L.AreaTitle_BarSetup				= "바 외형 설정"
L.AreaTitle_Behavior				= "바 작동 방식 설정"
L.AreaTitle_BarSetupSmall 			= "작은 바 설정"
L.AreaTitle_BarSetupHuge			= "커다란 바 설정"
L.AreaTitle_BarSetupVariance		= "가변적 바 설정"
L.EnableHugeBar 					= "커다란 바 사용 (일명 바 2)"
L.EnableVarianceBar 				= "타이머 바를 확장해서 스킬의 최대 대기 시간 표시"
L.VarianceColor						= "편차 바 색상"
L.VarianceTransparency				= "바 투명도"
L.VarianceTimerTextBehavior			= "편차 타이머 텍스트 작동 방식 설정"
L.ZeroatWindowEnds					= "타이머 마지막 지점을 0으로 설정"
L.ZeroatWindowStartPause			= "타이머 시작 지점을 0으로 하고 0에서 정지"
L.ZeroatWindowStartRestart			= "타이머 시작 지점을 0으로 하고 0에서 재시작"
L.ZeroatWindowStartNeg				= "타이머 시작 지점을 0으로 하고 0에서 음수로 진행"--Default
L.BarIconLeft 						= "왼쪽 아이콘"
L.BarIconRight 						= "오른쪽 아이콘"
L.BarIconPosition					= "아이콘 위치"
L.ExpandUpwards						= "위로 확장"
L.FillUpBars						= "채워나가기"
L.ClickThrough						= "마우스 동작 비활성화 (클릭 통과)"
L.Bar_Decimal						= "아래 시간보다 적으면 소수점 표시"
L.Bar_Alpha							= "불투명도"
L.Bar_EnlargeTime					= "아래보다 적은 시간의 바 확대 / 부드럽게"
L.Bar_AppearTime					= "아래보다 높은 시간의 바 숨김"--Used for when hidden bars show on the small bar anchor
L.Bar_HideLongBars					= "위의 기준값 미만의 타이머 바 숨김"
L.BarSpark							= "바 섬광 효과"
L.BarFlash							= "만료 전에 바 점멸"
L.BarSort							= "남은 시간 기준 정렬"
L.BarColorByType					= "속성별 색상"
L.Highest							= "가장 높은 순"
L.Lowest							= "가장 낮은 순"
L.NoBarFade							= "시작/종료시 색상 변화를 그라데이션 효과 대신 작은/큰 바 색을 사용"
L.BarInlineIcons					= "도감 아이콘 표시"--Deprecated
L.DisableRightClickBar				= "우클릭으로 타이머 취소 기능 사용 안함"
L.ShortTimerText					= "타이머 텍스트에 바꾼 주문 이름 사용"
L.HardcodedTimer					= "하드코딩된 타이머를 사용해서 (사용 가능할 때만) 주문 이름 변경이나 보고 싶지 않은 타이머 끄기 같은 없어진 기능 복구"
L.KeepBar							= "스킬 시전 전까지 타이머를 계속 활성화"
L.KeepBar2							= "(모드에서 지원할 때만)"
L.FadeBar							= "사정거리를 벗어난 스킬의 타이머 바 숨김"
L.BarSkin							= "바 스킨"
L.InlineIconsDropdown				= "도감 속성 아이콘 스타일"
L.SingleLargeIcon					= "큰 아이콘 1개"
L.DoubleLargeIcons					= "큰 아이콘 2개"
L.DoubleInlineIcons					= "전부 큰 아이콘으로"
L.StackedMiniIcons					= "작은 아이콘 뭉치"

-- Panel: Pull, Break, Combat
L.Panel_PullBreakCombat				= "풀링과 휴식"

L.Area_SoundOptions					= "효과음 설정"

-- Tab: Global Disables & Filters
L.TabCategory_Filters	 			= "기능 끄기 및 필터"
L.Area_DBMFiltersSetup				= "DBM 기능 필터 가이드"
L.Area_BlizzFiltersSetup			= "블리자드 기본 기능 필터 가이드"

-- Panel: Toggle DBM Features
L.Panel_SpamFilter					= "DBM 기능 끄기"

L.Area_Global_Toggles				= "전체 기능 켜기/끄기"
L.NoWarnings						= "모든 DBM 알림 끄기"
L.NoTimers							= "DBM 타이머 바 끄기 (이 옵션을 켰더라도 텍스트 타이머는 계속 표시됨)"

L.Area_SpamFilter_SpecFeatures		= "세부 알림 기능 (위에서 전체 비활성화를 하지 않을 때만 적용)"
L.SpamBlockNoShowAnnounce			= "모든 알림 및 효과음 재생 안함"
L.SpamBlockNoSpecWarnText			= "특수 알림 텍스트 표시 안함"
L.SpamBlockNoSpecWarnFlash			= "특수 알림에 화면 점멸 사용 안함"
L.SpamBlockNoSpecWarnVibrate		= "특수 알림에 컨트롤러 진동 안함"
L.SpamBlockNoSpecWarnSound			= "특수 알림 효과음 재생 안함 (초읽기와 음성팩 메뉴에서 활성화된 음성팩은 계속 작동)"

L.Area_Private_Aura_Features		= "오라 기능"
L.SpamBlockNoPrivateAuraSound		= "오라 효과음 등록 안함"
L.SpamBlockNoPrivateAuraFrame		= "오라 프레임 표시 안함"

L.Area_SpamFilter_Timers			= "세부 타이머 기능 (위에서 전체 비활성화를 하지 않을 때만 적용)"
L.SpamBlockNoShowBossTimers			= "던전/레이드 보스 타이머 표시 안함"
L.SpamBlockNoShowTrashTimers		= "던전/레이드 일반몹 타이머 표시 안함 (참고: 이름표의 쿨타임도 표시되지 않습니다)"
L.SpamBlockNoShowEventTimers		= "이벤트나 알림 타이머 표시 안함 (대기열, 보스 재생성 등)"
L.SpamBlockNoShowUTimers			= "사용자 전송 타이머 표시 안함 (사용자 지정/풀링/휴식)"
L.SpamBlockNoCountdowns				= "초읽기 음성 재생 안함"
L.SpamBlockNoTLColors				= "블리자드 기본 타임라인 색상 설정 안함 (참고: DBM 바 색상도 함께 비활성화 됩니다)"

L.Area_SpamFilter_Nameplates		= "이름표"
L.SpamBlockNoNameplate				= "특수한 보스 패턴의 스킬 아이콘을 이름표에 표시 안함 (예: 적에게 버프나 디버프 거는 패턴)"
L.SpamBlockNoNameplateCD			= "스킬 쿨타임 타이머 아이콘을 이름표에 표시 안함"
L.SpamBlockNoNameplateCasts			= "스킬 시전시 아이콘을 이름표에 표시 안함"
L.SpamBlockNoBossGUIDs				= "타이머를 보유한 스킬의 쿨타임 타이머 아이콘을 이름표에 표시 안함\n(보통 던전 보스에 적용)"
L.AlwaysKeepNPs						= "쿨타임 타이머 아이콘을 만료됐어도 스킬 재시전까지 유지"

L.Area_SpamFilter_Misc				= "기타"
L.SpamBlockNoSetIcon				= "대상에 공격대 징표를 자동으로 설정하지 않음"
L.SpamBlockNoRangeFrame				= "거리 창을 자동으로 표시 안함"
L.SpamBlockNoInfoFrame				= "정보 창을 자동으로 표시 안함"
L.SpamBlockNoYells					= "말풍선 알림 사용 안함"
L.SpamBlockNoNoteSync				= "메모 공유 수락 안함"
L.SpamBlockAutoGossip				= "NPC 대화 자동 수락 안함"

L.Area_Restore						= "DBM 복구 설정 (DBM이 보스 모드 종료시 이전 사용자 설정 상태로 돌아갈 지 여부를 설정)"
L.SpamBlockNoIconRestore			= "아이콘 설정 상태를 저장하지 않고 전투 종료시 원래대로 복구"
L.SpamBlockNoRangeRestore			= "모드가 '숨김' 명령을 내렸을 때 이전 설정 상태로 거리 창 복구 안함"

L.Area_PullTimer					= "풀링, 휴식, 사용자 지정 바 관련 필터 설정"
L.DontShowPTNoID					= "같은 지역에 없는 사용자가 보낸 DBM 풀링 타이머 차단"
L.DontShowPT						= "풀링/휴식 타이머 표시 안함"
L.DontShowPTText					= "풀링/휴식 알림 텍스트 표시 안함"
L.DontPlayPTCountdown				= "풀링/휴식/사용자 지정 초읽기 전구간 음성 재생 안함"
L.PT_Threshold						= "풀링/휴식/사용자 지정 타이머 초읽기 기준"

-- Panel: Reduce Information
L.Panel_ReducedInformation			= "정보량 줄이기"

L.Area_SpamFilter_Anounces			= "알림 관련 기능 끄기 및 필터 설정"
L.SpamBlockNoShowTgtAnnounce		= "대상자 알림 중 타인에게 영향이 없는 것은 알림과 효과음 출력하지 않음 (DBM 기능 카테고리에서 전체 끄기를 설정하면 이 설정 무시)"
L.SpamBlockNoTrivialSpecWarnSound	= "현재 레벨에 맞는 콘텐츠 이외에는 특수 알림 효과음 재생이나 화면 점멸 효과 사용 안함 (대신 사용자가 선택한 정규 알림 효과음 재생)"

L.Area_SpamFilter					= "스팸 방지 필터 설정"
L.DontShowFarWarnings				= "멀리 떨어진 곳의 이벤트에 대한 알림 및 바 표시 안함"
L.StripServerName					= "알림, 타이머, 거리 검사, 정보 창에서 이름에 서버명 제거"
L.FilterVoidFormSay2				= "공허의 형상일땐 공격대 징표나 초읽기를 말풍선으로 표시 안함 (그 외 말풍선 알림은 작동)"

L.Area_SpecFilter					= "역할 관련 필터 설정"
L.FilterDispels						= "해제 주문이 쿨타임일땐 해제 알림 보지 않기"
L.FilterCrowdControl				= "메즈기가 쿨타임일땐 메즈 기반 차단 알림 보지 않기"
L.FilterTrashWarnings				= "추종자, 일반, 저레벨 던전에선 일반몹 알림 보지 않기"

L.Area_BInterruptFilter				= "보스 차단 알림 필터 설정"
L.FilterTargetFocus					= "현재 대상/주시 대상/액션 대상(적)이 아니면 알림 표시 안함"
L.FilterInterruptCooldown			= "차단 주문이 쿨타임일땐 표시 안함"
L.FilterInterruptHealer				= "힐러일때 표시 안함"
L.FilterInterruptNoteName			= "시전 횟수가 포함되어 있는 차단 알림에서 사용자 정의 메모에 내 이름이 없으면 표시 안함"--Only used on bosses, trash mods don't assign counts
L.Area_BInterruptFilterFooter		= "필터를 선택하지 않으면 모든 차단 알림이 표시됩니다 (스팸이 될 수 있음)\n일부 모드에선 매우 중요한 주문일 경우 필터 설정이 완전히 무시될 수 있습니다"
L.Area_TInterruptFilter				= "일반몹 차단 알림 필터 설정"--Reuses above 3 strings

-- Panel: Blizzard Features
L.Panel_HideBlizzard				= "블리자드 기본 기능 차단"
--Toast
L.Area_HideToast					= "블리자드 토스트 알림 비활성화 (팝업)"
L.HideGarrisonUpdates				= "보스 전투 중 추종자 토스트 알림 숨기기"
L.HideGuildChallengeUpdates			= "보스 전투 중 길드 도전 과제 토스트 알림 숨기기"
--Cut Scenes
L.Area_Cinematics					= "게임내 컷신 재생 차단"
L.DuringFight						= "보스 전투 중 컷신 재생 차단"--uses explicite IsEncounterInProgress check
L.InstanceAnywhere					= "던전이나 공격대 인스턴스에서 비전투 컷신 재생 차단"
L.NonInstanceAnywhere				= "위험: 야외 컷신 재생 차단 (권장하지 않음)"
L.OnlyAfterSeen						= "위 선택 사항에 해당되는 것 중 1회 이상 본 컷신만 재생 차단 (스토리 이해를 위해 한번은 보도록 의도된 옵션이며 사용을 강력히 권장합니다)"
--Sound
L.Area_Sound						= "게임내 소리 차단"
L.DisableSFX						= "보스 전투 중 효과 음량 비활성화"
L.DisableAmbiance					= "보스 전투 중 환경 음량 비활성화"
L.DisableMusic						= "보스 전투 중 배경음악 음량 비활성화 (참고: 옵션을 켜면 이벤트 효과음에서 보스 전투 배경음을 설정해도 재생이 되지 않습니다)"
--Other
L.Area_HideBlizzard					= "그 외 성가신 블리자드 기본 UI 요소 비활성화 및 숨김"
L.HideBossEmoteFrame				= "보스 전투 중 보스 경고 숨기기"
L.HideWatchFrame					= "추적중인 업적이 없고 신화+ 난이도가 아니라면 보스 전투시 퀘스트 추적 프레임 숨기기"
L.HideQuestTooltips					= "보스 전투 중 툴팁에서 퀘스트 목표 숨기기"--Currently hidden (NYI)
L.HideBlizzardTimeline				= "보스 전투 중 블리자드 기본 공격대 타임라인 숨기기"

-- Panel: Raid Leader Controls
L.Tab_RLControls					= "공대장 제어 설정"
L.Area_FeatureOverrides				= "기능 무시 설정"
L.OverrideIcons 					= "공격대에서 자신 포함 모든 사용자들의 공격대 징표 설정을 비활성화"-- (Use override instead of disable if you want DBM to do marking under your terms)
L.OverrideSay						= "공격대에서 자신 포함 모든 사용자들의 말풍선/일반 대화 메시지 설정 비활성화"
L.DisableStatusWhisperShort			= "공격대/파티의 현재 상태/답변 귓속말 비활성화"--Duplicated from privacy but makes sense to include option in both panels
L.DisableGuildStatusShort			= "공격대/파티의 길드와 연동된 공략 진도 메시지 비활성화"--Duplicated from privacy but makes sense to include option in both panels

L.Area_ConfigOverrides				= "기능 강제 적용 설정 (미구현, 향후 구현 예정)"--NYI
L.OverrideBossAnnounceOptions		= "모든 DBM 사용자의 보스 모드 알림 설정을 내 설정대로 적용"--NYI
L.OverrideBossTimerOptions			= "모든 DBM 사용자의 보스 모드 타이머 바 설정을 내 설정대로 적용"--NYI
L.OverrideBossIconOptions			= "모든 DBM 사용자의 보스 모드 공격대 징표 설정을 내 설정대로 적용 (위의 설정에서 공격대 징표를 비활성화했다면 이 설정은 무시합니다)"--NYI
L.OverrideBossSayOptions			= "모든 DBM 사용자의 보스 모드 말풍선 설정을 내 설정대로 적용 (위의 설정에서 말풍선을 비활성화했다면 이 설정은 무시합니다)"--NYI
L.ConfigAreaFooter					= "이곳의 설정들은 전투 시작시 임시로 사용자에게 강제 적용되는 것으로 저장된 개인 설정은 바꾸지 않습니다."
L.ConfigAreaFooter2					= "모든 역할들의 설정을 검토하는 것을 권장하며 탱커나 그밖에 필요로 하는 역할의 타이머 바/경고 설정을 제외하지 마세요"

L.Area_receivingOptions				= "수신 설정 (미구현, 향후 구현 예정)"--NYI
L.NoAnnounceOverride				= "공대장의 알림 강제 적용을 수락하지 않습니다."--NYI
L.NoTimerOverride					= "공대장의 타이머 바 강제 적용을 수락하지 않습니다."--NYI
L.ReplaceMyConfigOnOverride			= "경고: 강제 적용시 공대장의 설정이 내 모드 설정을 대체하게 되며 되돌릴 수 없습니다"--NYI
L.ReceivingFooter					= "공격대 징표와 말풍선 설정이 주변 다른 사람들에게 적용되고 나면 나만 예외로 빠질 수 없습니다"--NYI
L.ReceivingFooter2					= "이러한 설정을 활성화했을때 내 설정이 의도한 것과 충돌할 경우 당신과 공대장 둘만 조정하면 됩니다"--NYI
L.ReceivingFooter3					= "'내 모드 설정을 대체'를 활성화하면 당신의 원래 설정은 강제 적용된 설정에 의해 지워질 것입니다"--NYI


L.TabFooter							= "이 패널의 모든 설정은 당신이 공격대/공찾 공대장일때만 작동합니다"

-- Panel: Privacy
L.Tab_Privacy 						= "자동 응답 및 사생활 보호"
L.Area_WhisperMessages				= "귓속말 설정"
L.AutoRespond 						= "전투 중 자동 귓속말 답변"
L.WhisperStats 						= "귓속말 답변에 처치/전멸 통계 포함"
L.DisableStatusWhisper 				= "공격대 전반에 관한 상태 보고 귓속말을 끕니다. (공대장 권한 필요) 일반/영웅/신화 레이드와 신화+ 던전에만 적용됩니다"
L.Area_SyncMessages					= "애드온 동기화 설정"
L.DisableGuildStatus 				= "동기화된 길드에게 레이드 진도 알림 메시지를 받지 않습니다. 공대장일 경우 이 옵션이 공격대 내 모든 DBM 사용자에게 적용됩니다"
L.EnableWBSharing 					= "길드와 같이 필드 보스 전투를 시작/처치시 같은 서버에 있는 배틀넷 친구에게 공유합니다."

-- Tab: Frames & Integrations
L.TabCategory_Frames				= "창 및 통합 기능"
L.Area_NameplateInfo					= "DBM 이름표 오라 정보"
-- Panel: InfoFrame
L.Panel_InfoFrame					= "정보 창"

-- Panel: Range
L.Panel_Range						= "거리 창"

-- Panel: Nameplate
L.Panel_Nameplates					= "이름표"
L.Plater_Config						= "Plater 설정창 열기"
L.ThreatPlates_Config				= "Threat Plates 설정창 열기"
L.Area_NPStyle						= "외형 (참고: Plater를 사용하지 않을 때만 설정이 가능합니다)"
L.NPAuraText						= "이름표 아이콘에 타이머 텍스트 표시"
L.NPAuraSize						= "아이콘 픽셀 크기 (정사각형)"
L.NPIcon_BarOffSetX 				= "아이콘 위치 조정 X"
L.NPIcon_BarOffSetY 				= "아이콘 위치 조정 Y"
L.NPIcon_GrowthDirection 			= "아이콘 생성 방향"
L.NPIcon_Spacing		 			= "아이콘 간격"
L.NPIcon_MaxTextLen		 			= "텍스트 최대 길이"
L.NPIconAnchorPoint		 			= "아이콘 기준점"
L.NPDemo							= "테스트 (이름표 보이는데서만 작동)"
L.FontTypeTimer						= "타이머 글꼴 선택"
L.FontTypeText						= "텍스트 글꼴 선택"
L.AuraDurationFontSize				= "지속시간 글꼴 크기"
L.AuraDurationFontColor				= "지속시간 글꼴 색상"
L.AuraDurationEmphasizeAt			= "다음 시간 미만일 때 지속시간 강조"
L.AuraDurationEmphasizeColor		= "강조된 지속시간 색상"
L.AuraIconZoom						= "아이콘 확대"
L.AuraShowDecimalSeconds			= "소수점 초 표시"
L.AuraDecimalThreshold				= "이 시간 이하일 때 소수점 표시"
L.AuraStackFontSize					= "중첩 글꼴 크기"
L.AuraStackFontColor				= "중첩 글꼴 색상"
L.AuraShowStacks						= "중첩 텍스트 표시"
L.AuraShowDispelBorder				= "해제 속성 테두리 표시"
L.AuraShowCooldownSwipe				= "쿨타임 회전 표시"
L.AuraShowGlow						= "오라가 활성화된 동안 아이콘 반짝임"
L.AuraSortOrder						= "오라 정렬 순서"
L.AuraSortDefault					= "기본 블리자드식 정렬"
L.AuraSortShortDurationFirst		= "짧은 지속 시간 우선"
L.AuraSortLongDurationFirst		= "긴 지속 시간 우선"

L.Area_NPGlow						= "반짝임 (참고: Plater를 사용하지 않을 때만 반짝임 설정이 가능합니다)"
L.NPIcon_GlowBehavior				= "쿨타임 아이콘 반짝임 작동 방식"
L.NPIcon_CastGlowBehavior			= "시전 아이콘 반짝임 작동 방식"
L.NPIcon_GlowNone					= "반짝임 사용 안함"
L.NPIcon_GlowImportant				= "중요한 주문의 쿨타임/시전 시간 만료시 반짝임"
L.NPIcon_GlowAll					= "모든 주문의 쿨타임/시전 시간 만료시 반짝임"
L.NPIcon_GlowTypeCD					= "쿨타임 아이콘 반짝임 종류"
L.NPIcon_GlowTypeCast				= "시전 아이콘 반짝임 종류"
L.NPIcon_Pixel						= "픽셀"
L.NPIcon_Proc						= "스킬 발동 (첫 발동시 시각 효과 버그)"
L.NPIcon_AutoCast					= "자동 시전"
L.NPIcon_Button						= "버튼"

-- Misc
L.Area_General						= "일반"
L.Area_Position						= "위치"
L.Area_Style						= "외형"

L.FontSize							= "글꼴 크기"
L.FontStyle							= "글꼴 속성"
L.FontColor							= "글꼴 색상"
L.FontShadow						= "그림자"
L.FontType							= "글꼴 선택"

L.FontHeight	= 16



-- Testing


L.Test								= "테스트"


L.BossModTColor						= "바 색상"
L.BossModColor						= "텍스트 색상"
L.ColorCustom						= "사용자 지정"
L.BossModCVoice						= "초읽기 음성"
L.BossModSWSound					= "알림 소리"
L.BossModOptions					= "옵션"
L.BossModRegular					= "일반"
L.BossModSpecial					= "특수"
L.BossModAuto						= "자동 - %s (제작자 기본값)"
L.BossModAutoShort					= "자동"
L.BossModRegularSound				= "음성팩 / 경고"
L.BossModNote						= "메모"
L.ShareNoteOnSave					= "저장할 때 메모 공유"
L.BossModProfileChanged				= "프로필이 변경되었습니다. 현재 프로필을 편집하려면 설정창을 다시 여세요."
