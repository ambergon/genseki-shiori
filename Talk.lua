


-- トークの終了処理
-- {{{
function EXIT_TALK()
    SHIORI_VERSION=nil

    MODE_DEV=nil
    DIRECTORY=nil

    CLIPBOARD=nil

    branch=nil
    BRANCHES=nil
    AI_URL=nil
    X_API_KEY=nil
end
-- }}}

-- トーク関係のリクエストをまとめる。
function REQUEST_TALK( Requests )
    -- -- {{{
    -- -- デバッグ用コピペ
    -- for k, v in pairs( Requests ) do
    --     print(k, v)
    -- end
    -- -- }}}

--------基本------------------------------------------------------
    -- {{{
    -- OnFirstBoot
    if Requests[ "ID" ] == "OnFirstBoot" then
    end
    -- }}}
    -- {{{
    -- OnBoot
    if Requests[ "ID" ] == "OnBoot" then
        -- OSチェックイベントを飛ばす。
        return "\\s[0]ハローワールド!"
    end
    -- }}}
    -- {{{
    -- OnClose
    if Requests[ "ID" ] == "OnClose" then
        return "ぐっばい!"
    end
    -- }}}
    -- -- {{{
    -- -- OnWindowStateRestore / 最小化復帰
    -- if Requests[ "ID" ] == "OnWindowStateRestore" then
    --     return ""
    -- end
    -- -- }}}
    -- {{{
    -- OnSurfaceRestore
    if Requests[ "ID" ] == "OnSurfaceRestore" then
        return "\\1\\b[-1]\\0\\b[-1]\\s[0]"
    end
    -- }}}

    -- {{{
    -- OnCommunicate
    if Requests[ "ID" ] == "OnCommunicate" then
        if Requests[ 'Reference1' ] == "" then
            -- 半角へ。
            _ = ghostTyping( 26 )
            return '\\![close,communicatebox]'
        end
    end
    -- }}}
    -- {{{
    -- OnCommunicateCancel
    if Requests[ "ID" ] == "OnCommunicateInputCancel" then
        -- 半角へ。
        _ = ghostTyping( 26 )
    end
    -- }}}

    -- {{{
    -- OnExecuteHTTPComplete
    if Requests[ "ID" ] == "OnExecuteHTTPComplete" then
        -- {{{
        -- -- キーと値のペアを抽出
        -- for key, value in pairs( j ) do
        --     print( key .. " : " .. value )
        -- end
        -- }}}
        if Requests[ 'Reference2' ] == AI_URL .. '/chat' or Requests[ 'Reference2' ] == AI_URL .. '/last/' .. branch then
            -- {{{
            -- [ 消費トークン% ][ branch名 ] 内容
            local j = jsonDecode( Requests[ 'Reference3' ] )
            if j[ 'reply' ] ~= nil then
                CLIPBOARD = j[ 'reply' ]
                local surf = ""
                if j[ 'icon' ] ~= nil then
                    surf = "\\s[" .. j[ 'icon' ] .. "]"
                end
                MARKER = "[" .. j[ 'usage_percent' ] .. "] " ..  j[ 'branch' ]
                return surf .. j[ 'reply' ]
            end
            return Requests[ 'Reference3' ]
            -- }}}
        elseif Requests[ 'Reference2' ] == AI_URL .. '/branches' then
            -- {{{
            -- 使用しているブランチ一覧を取得。補完候補へ。
            local j = jsonDecode( Requests[ 'Reference3' ] )
            if j[ 'branches' ] ~= nil then
                for key, value in pairs( j[ 'branches' ] ) do
                    if BRANCHES == nil or BRANCHES == "" then
                        BRANCHES = value
                    else
                        BRANCHES = BRANCHES .. "\x01" .. value
                    end
                end
            end
            -- }}}
        -- elseif Requests[ 'Reference2' ] == AI_URL .. '/repo_tracker' then
            -- 追跡リポジトリの追加。
        elseif Requests[ 'Reference2' ] == AI_URL .. '/reset' then
            return '\\COK'
        else
            print( Requests[ 'Reference3' ] )
            return Requests[ 'Reference3' ] 
        end
    end

    -- }}}
    -- {{{
    -- OnMouseClick
    if Requests[ "ID" ] == "OnMouseClick" then
        -- 左クリック
        if Requests[ 'Reference5' ] == "0" then
        end
    end
    -- }}}

--------開発------------------------------------------------------
    -- {{{
    -- MODE_DEV : KeyPress 
    if Requests[ "ID" ] == 'OnKeyPress' then
        -- 入力キー
        -- print( Requests[ "Reference0" ] )
        -- 装飾キー
        -- print( Requests[ "Reference4" ] )

        -- {{{
        -- C : set ClipBoard 
        if Requests[ "Reference0" ] == "c" then
            -- 必要ならここで置換とかさせよう。
            if CLIPBOARD ~= nil then
                setClipBoard( CLIPBOARD )
            end
            return '\\_qset ClipBoard\\_q' 
        end
        -- }}}
        -- {{{
        -- / : Open  CommunicateBox
        if Requests[ "Reference0" ] == "/" and Requests[ "Reference4" ] == "" then
            return '\\![open,communicatebox]'
        end
        -- }}}
        -- {{{
        -- : : Open  TeachBox( git )
        if Requests[ "Reference0" ] == ":" and Requests[ "Reference4" ] == "shift" then
            return '\\![open,teachbox]'
        end
        -- }}}
        -- {{{
        -- ESC : Close Balloon
        if Requests[ "Reference0" ] == "escape" then
            -- 半角へ。
            _ = ghostTyping( 26 )
            return "\\0\\b[-1]\\![close,communicatebox]"
        end
        -- }}}
    end
    return nil
    -- }}}
end




