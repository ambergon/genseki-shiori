
-- 初期化関数
-- {{{
function INIT( dir )
    -- 乱数発生器を初期化
    math.randomseed(os.time())

    -- {{{
    -- -- SHIORI 情報
    SHIORI_NAME , SHIORI_VERSION , SHIORI_AUTHOR = information();

    -- 自動処理
    -- TYPE            = "PLUGIN/2.0" or "SHIORI/3.0" 
    TYPE            = "SHIORI/3.0"
    -- CHARSET         = "Shift_JIS"
    CHARSET         = "UTF-8"
    DIRECTORY       = dir
    -- }}}
    
    -- -- デバッグ関係の変数を指定
    local FLAG_DEBUG_WINDOW   = 0
    local FLAG_PRINT_REQUEST  = 0
    local FLAG_PRINT_RESULT   = 0


    -- 優先設定でローカルの開発ファイルに依存するように変更する。
    if OVERRIDE_FLAG_DEBUG_WINDOW   == 1 then
        FLAG_DEBUG_WINDOW = 1
    end
    if OVERRIDE_FLAG_PRINT_REQUEST  == 1 then
        FLAG_PRINT_REQUEST = 1
    end
    if OVERRIDE_FLAG_PRINT_RESULT   == 1 then
        FLAG_PRINT_RESULT = 1
    end


    -- SAVEDATEの読み込み
    -- {{{
    local file = io.open( "SAVEDATA.txt" , "r" )
    if file then
        for line in file:lines() do
            local key, value = line:match("^(.-),(.+)$")
            if key and value then
                -- 数値に変換可能なら数値化
                local num = tonumber(value)
                if num ~= nil then
                    -- _G[key] = num
                    print( key , num )
                else
                    print( key , value)
                    -- _G[key] = value
                end
            end
        end
        file:close()
    end
    -- }}}


    return 
      FLAG_DEBUG_WINDOW 
    , FLAG_PRINT_REQUEST
    , FLAG_PRINT_RESULT

end
-- }}}

-- 終了関数
-- {{{
function EXIT( )
    EXIT_TALK()

    OVERRIDE_FLAG_DEBUG_WINDOW   =nil
    OVERRIDE_FLAG_PRINT_REQUEST  =nil
    OVERRIDE_FLAG_PRINT_RESULT   =nil
    MODE_DEV=nil

    TYPE=nil
    MARKER=nil
    OS=nil
    METHOD=nil
    SHIORI_NAME=nil
    SHIORI_AUTHOR=nil
    CHARSET=nil

    -- SAVEDATEの書き込み
    -- {{{
    local file = io.open( "SAVEDATA.txt" , "w" )
    -- ファイルが開けるならば
    if file then
        -- _G テーブルを反復処理
        for key, value in pairs(_G) do
            -- 各キーと値をファイルに書き込む
            if type( value ) == "number" or type( value ) == "string" then
                -- if not (type( value ) == "function" or type( value ) == "table" ) then
                file:write(tostring(key) .. "," .. tostring(value) .. "\n")
                -- print( key , type( value ) , value )
            end
        end
        file:close()
    else
        print( "ファイルを開くことができませんでした。" )
    end
    -- }}}
end
-- }}}

-- 何も返さない関数
-- {{{
function NoContent()
    return TYPE .. " 204 No Content\r\nCharset: " .. CHARSET .. "\r\n\r\n"
end
-- }}}
-- 文字列を栞の応答として返す関数
-- {{{
function Content( SakuraScript )
    if MARKER ~= nil then 
        return TYPE .. " 200 OK\r\nCharset: " .. CHARSET .. "\r\nValue: " .. SakuraScript .. "\r\nMarker: " .. MARKER .. "\r\n\r\n"
    end
    return TYPE .. " 200 OK\r\nCharset: " .. CHARSET .. "\r\nValue: " .. SakuraScript .. "\r\n\r\n"
end
-- }}}

-- dllから呼ばれる関数。
-- nil を返すと辞書が読み込みなおされたあと、NoContentが飛ぶ。
-- {{{
function REQUEST( Request )
    -- {{{
    -- クエリの分割
    -- {{{
    -- METHOD  = GET or NOTIFY
    local header_start_pos, header_end_pos = string.find( Request , "\r\n")
    -- \r\n までの部分文字列を返す
    local Header = string.sub( Request , 1, header_start_pos - 1)
    -- print( Header )
    METHOD , _ = string.match( Header , "^(%S+)%s+(%S+)$")
    -- }}}
    -- 各種クエリを分割する。
    -- Requests[ 'ID' ]
    -- Requests[ 'Reference0' ] ...
    -- {{{
    local Requests = {}
    local parts = {}
    for part in string.gmatch( Request , '([^\r]+)\r\n' ) do
        table.insert( parts , part )
    end
    -- 最後の部分を追加
    local lastPart = Request:match( ".*\r\n([^\n]+)$" )
    if lastPart then
        table.insert( parts , lastPart )
    end

    -- 分割された部分を改行して出力
    for _ , part in ipairs( parts ) do
        -- print( part )

        -- 先頭の: で分割
        local key , value = string.match( part , '([^:]*): (.*)' )

        -- 両辺があるときのみ代入
        if key ~= nil and value ~= nil then
            Requests[key] = value
            -- if key and value then
        end
    end


    -- }}}

    -- デバッグ用関数。
    -- -- {{{
    -- for k, v in pairs( Requests ) do
    --     print(k, v)
    -- end
    -- -- }}}

    -- ID要素が無いものはNoContent
    -- {{{
    if Requests[ "ID" ] == nil then 
        return NoContent()
    end
    -- }}}

    -- }}}
    -- {{{
    -- SHIORI必須関数
    --{{{
    if Requests[ "ID" ]         == "name" then
        return TYPE .. " 200 OK\r\nCharset: " .. CHARSET .. "\r\nValue: " .. SHIORI_NAME.. "\r\n\r\n"
    end
    -- }}}
    -- {{{
    if Requests[ "ID" ]         == "craftman" then 
        return TYPE .. " 200 OK\r\nCharset: " .. CHARSET .. "\r\nValue: " .. SHIORI_AUTHOR .. "\r\n\r\n"
    end
    -- }}}
    -- {{{
    if Requests[ "ID" ]         == "version" then 
        return TYPE .. " 200 OK\r\nCharset: " .. CHARSET .. "\r\nValue: " .. SHIORI_VERSION .. "\r\n\r\n"
    end
    -- }}}
    -- }}}
    -- {{{
    -- プラグイン必須関数。
    -- {{{
    if Requests[ "ID" ] == "OnMenuExec" then
        return NoContent()
        -- return nil
    end
    -- }}}
    -- }}}
    -- {{{
    -- マーカーを管理
    MARKER = nil
    if MODE_DEV  == 1 and Requests[ "ID" ] ~= nil then
        MARKER = Requests[ "ID" ]
    end
    -- }}}
    -- -- {{{
    -- -- デバッグ用コピペ
    -- for k, v in pairs( Requests ) do
    --     print(k, v)
    -- end
    -- -- }}}
    -- -- {{{
    -- -- フォント検索
    -- if Requests[ "ID" ] == "OnNotifyFontInfo" then
    --     for k, v in pairs( Requests ) do
    --         if v == "BIZ UDゴシック" then
    --             print(k, v)
    --         end
    --     end
    -- end
    -- -- }}}
    -- -- {{{
    -- -- 現在のゴーストの状態を取得する。
    -- if Requests[ "Status" ] ~= nil then
    --     print( Requests[ "Status" ] )
    -- end
    -- -- }}}
    -- -- {{{
    -- -- SSPに登録されている情報を調べる。
    -- if Requests[ "ID" ] == "OnNotifyUserInfo" then
    --     print( '呼び方'     , Requests[ 'Reference0' ] )
    --     print( 'フルネーム' , Requests[ 'Reference1' ] )
    --     print( '誕生日'     , Requests[ 'Reference2' ] )
    --     print( '性別'       , Requests[ 'Reference3' ] )
    -- end
    -- -- }}}


    -- -- システム
    -- {{{
    -- 入力半角・全角補助 / 補完
    if Requests[ "ID" ] == "inputbox.autocomplete" and Requests[ 'Reference0' ] == 'communicatebox' then
        -- 全角にする。
        _ = ghostTyping( 22 )
    end
    -- }}}


    -- ゴースト一覧を補完候補として登録する。
    -- -- {{{
    -- if Requests[ "ID" ] == "installedghostname" then
    --     for k, v in pairs( Requests ) do
    --         -- Referenceから始まる要素使用する。
    --         if string.sub( k , 1 , 9) == "Reference" then
    --             ghostnamelist = ghostnamelist .. v .. "\x01"
    --         end
    --     end
    -- end
    -- if Requests[ "ID" ] == "inputbox.autocomplete" then
    --     -- if Requests[ "Reference0" ] == "communicatebox" then
    --     --     return Content( ghostnamelist )
    --     -- end
    --     -- if Requests[ "Reference0" ] == "teachbox" then
    --     -- -- inputboxでだけ、ゴースト名を補完するように変更。
    --     -- if Requests[ "Reference0" ] == "inputbox" then
    --     --     return Content( ghostnamelist )
    --     -- end
    -- end
    -- -- }}}
    -- {{{
    -- R : Reload
    if Requests[ "ID" ] == "OnKeyPress" then
        if MODE_DEV == 1 and Requests[ "Reference0" ] == "r" then
            return nil
        end
    end
    -- }}}

    -- トーク           : Talk.lua
    -- {{{
    local talk_res = REQUEST_TALK( Requests )
    if talk_res ~= nil then
        return Content( talk_res )
    end
    -- }}}
    return NoContent()
end
-- }}}


            


