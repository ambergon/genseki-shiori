














function INIT_MENU()
end
function EXIT_MENU()
end

function REQUEST_MENU( Requests )

    -- -- メニューシステム
    -- メニュー表示
    -- {{{
    if Requests[ "ID" ] == "OnMenu" then
        return MENU()
    end
    -- }}}

    -- 他ゴーストとの対応一覧
    -- {{{
    if Requests[ "ID" ] == "OnMenuGhostList" then
        return MenuGhostList( Requests[ "Reference0" ] )
    end
    -- }}}

    -- トーク間隔
    -- {{{
    if Requests[ "ID" ] == "OnSetting.TALK_INTERVAL" then
        local x = [[\p3\b[2]\_q[ トーク間隔 ] 
        \q[最速    ,OnSetting.TALK_INTERVAL.Set,5]
        \q[30秒    ,OnSetting.TALK_INTERVAL.Set,30]
        \q[45秒    ,OnSetting.TALK_INTERVAL.Set,45]
        \q[60秒    ,OnSetting.TALK_INTERVAL.Set,60]
        \q[90秒    ,OnSetting.TALK_INTERVAL.Set,90]
        \q[120秒   ,OnSetting.TALK_INTERVAL.Set,120]
        \q[300秒   ,OnSetting.TALK_INTERVAL.Set,300]
        \q[静かに  ,OnSetting.TALK_INTERVAL.Set,0]
        \_q]] 
        return ( x )
    end
    if Requests[ "ID" ] == "OnSetting.TALK_INTERVAL.Set" then
        local a = tonumber( Requests[ 'Reference0' ] )
        if a == nil then
            a = 0
        end
        TALK_INTERVAL_COUNT = 0
        TALK_INTERVAL = a
        return ( "\\p3設定しました。" )
    end
    -- }}}

    -- サーフェス連結
    -- {{{
    if Requests[ "ID" ] == "OnDo.Concatenation" then
        return "\\p3\\![set,sticky-window,0,1,2]\\![set,zorder,0,1,2]がっちゃんこ!"
    end
    -- }}}
    -- サーフェス連結解除
    -- {{{
    if Requests[ "ID" ] == "OnCancel.Concatenation" then
        return "\\p3\\![reset,sticky-window]再起動したら戻っちゃうから注意するんやで。"
    end
    -- }}}
    

    return nil
end


-- SITUATION[ check ] == check をカウントする
-- {{{
function countDublicateFTA( check )
    local fta = {}
    if     check=="CHANGE"      then
        fta = Change_FTA
    elseif check=="CALL"        then
        fta = Call_FTA  
    elseif check=="CHANGED"     then
        fta = Changed_FTA
    elseif check=="CALLED"      then
        fta = Called_FTA
    elseif check=="COUNTER"     then
        fta = Counter_FTA
    elseif check=="COUNTERBOOT" then
        fta = CounterBoot_FTA 
    end

    -- 条件分だけ検索し、マッチしたものを抜き出す。
    local _fta = {}
    for _ , tbl in ipairs( fta ) do
        for _ , t in ipairs( tbl[1] ) do
            if t[1] == "CHANGE" or t[1] == "CHANGED" or t[1] == "CALL" or t[1] == "CALLED" then
                -- print( t[1] , t[2] )
                table.insert( _fta , t )
                break
            end
        end
    end

    -- 重複カウントリストを作成
    local _res = {}
    for _ , t in pairs( _fta ) do
        local n = t[2]
        n = n:gsub("^S", "")
        if not _res[ n ] then
            _res[ n ] = 1
        else
            _res[ n ] = _res[ n ] + 1
        end
    end

    -- res[ゴースト名] = 重複カウント 
    return _res
end
-- }}}



prefix_menu = "\\p3\\b[6]\\_q\\_a[OnMenu][ メニュー ]\\_a\\n"
suffix_menu = "\\n\\n--Exit------------------------\\n\\![*]\\q[閉じる,]\\_q"
-- {{{
function MENU()
    -- \![*]天気 : ]] .. getWeatherName( SITUATION.WEATHER ).. [[ 
    local menu = prefix_menu .. [[
    --System----------------------
    \![*]季節 : ]] .. getSeasonName( SITUATION.SEASON )  .. [[ 
    \![*]時間 : ]] .. getTimeName( SITUATION.TIME )      .. [[ 
    \![*]場所 : ]] .. getWhereName( SITUATION.WHERE )    .. [[ 

    --Config----------------------
    \![*]\q[ランダムトーク間隔,OnSetting.TALK_INTERVAL] ]]  .. TALK_INTERVAL                .. "\\n" ..
    [[\![*]サーフェスの連結を \_a[OnCancel.Concatenation][ 解除 ]\_a/\_a[OnDo.Concatenation][ 結合 ]\_a]] .. "\\n" ..
    [[
    \n--Infomation------------------
    \![*]起動トーク       : ]]                            .. tostring( #Boot_FTA        ) .. "\\n" ..
    [[\![*]終了トーク       : ]]                          .. tostring( #Close_FTA       ) .. "\\n" ..
    [[\![*]ランダムトーク : ]]                            .. tostring( #Random_FTA      ) .. "\\n" ..
    [[\![*]撫で反応       : ]]                            .. tostring( #Nade_FTA        ) .. "\\n" ..
    [[\![*]つつき反応       : ]]                          .. tostring( #Touch_FTA       ) .. "\\n" .. [[
    \n--Interaction-----------------
    \_a[OnMenuGhostList,CHANGE][切り替え  .  : 対応ゴースト]\_a
    \_a[OnMenuGhostList,CALL][呼び出し  .  : 対応ゴースト]\_a
    \_a[OnMenuGhostList,CHANGED][切り替え (受) : 対応ゴースト]\_a
    \_a[OnMenuGhostList,CALLED][呼び出し (受) : 対応ゴースト]\_a
    \_a[OnMenuGhostList,COUNTER][切り替え (連続) : 対応ゴースト]\_a
    \_a[OnMenuGhostList,COUNTERBOOT][切り替え (連続・受) : 対応ゴースト]\_a
    ]] .. suffix_menu

    return menu
end
-- }}}
-- {{{
function MenuGhostList( check )
    local z = countDublicateFTA( check )
    local y = ""
    for k , v in pairs( z ) do
        -- print( k,v)
        y = y .. k .. "(" .. v .. ")" .. "\\n"
    end

    local menu = prefix_menu .. "--対応済みゴースト-----------------\\n\\n" .. y .. "\\n\\n括弧の中身はトーク数" .. suffix_menu
    return menu 
end
-- }}}







