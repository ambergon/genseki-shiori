






function REQUEST_DRAW( Requests )



    -- ドローメニューの書き換え
    -- {{{
    -- # sakura
    ---- おすすめ
    if Requests[ "ID" ] == "recommendrootbutton.visible" then
        return "1"
    end
    if Requests[ "ID" ] == "recommendrootbutton.caption" then
        return "ミスティーのアンテナ"
    end

    -- ポータル
    if Requests[ "ID" ] == "portalrootbutton.visible" then
        return "1"
    end
    if Requests[ "ID" ] == "portalrootbutton.caption" then
        return "ぽーたる"
    end
    if Requests[ "ID" ] == "sakura.portalsites" then
        -- local aa = "項目名" .. string.char(1) .. "移行先URL" .. string.char(1) .. "サムネ用URL" .. string.char(1) .. "script:aiueo" .. string.char(2)
        local aa = "作者の徘徊場所 : うかどん" .. string.char(1) 
        .. "https://ukadon.shillest.net/deck/getting-started" .. string.char(1) 
        .. "https://ukadon-cache.shillest.net/system/site_uploads/files/000/000/001/@1x/76121c39bb97d3b7.png" .. string.char(1) 
        .. "\\p3感想を投げつけたら草葉の陰から喜ぶでよ。" .. string.char(2)

        .. "SSPのバグ報告場所" .. string.char(1) 
        .. "https://bts.shillest.net/my_view_page.php" .. string.char(1) 
        .. "" .. string.char(1) 
        .. "\\p3SSPのバグの数を数えろ。" .. string.char(2) 

        .. "ひねり出せ!ランダムトーク! ランダム単語帳" .. string.char(1) 
        .. "https://tango-gacha.com/" .. string.char(1) 
        .. "" .. string.char(1) 
        .. "\\p3お前もゴースト作者にならないか?" .. string.char(2) 

        return aa
    end

    -- ネットワーク更新
    if Requests[ "ID" ] == "updatebutton.caption" then
        return "おんらいんあっぷでーと : " .. OnlineUpdate
    end
    if Requests[ "ID" ] == "updatebutton.visible" then
        -- デバッグ可能モードなら更新できないように
        if MODE_DEV == 1 then
            return "0"
        end
    end

    ----------------------------------------------------------------------

    -- アンインストール
    if Requests[ "ID" ] == "vanishbutton.caption" then
        return "さよなら"
    end
    if Requests[ "ID" ] == "vanishbutton.visible" then
        -- デバッグモードではアンインストールを抑制
        if MODE_DEV == 1 then
            return "0"
        end
    end
    
    ----------------------------------------------------------------------
    
    -- RSS/ヘッドライン
    if Requests[ "ID" ] == "headlinesenserootbutton.caption" then
        return "-"
    end
    if Requests[ "ID" ] == "headlinesenserootbutton.visible" then
        return "0"
    end
    
    -- プラグイン
    if Requests[ "ID" ] == "pluginrootbutton.caption" then
        return "道具箱"
    end
    
    -- メールチェック
    if Requests[ "ID" ] == "biffbutton.caption" then
        return "-"
    end
    if Requests[ "ID" ] == "biffbutton.visible" then
        return "0"
    end
    
    -- シェル倍率
    if Requests[ "ID" ] == "shellscalerootbutton.caption" then
        return "ガリバートンネル"
    end

    -- 機能
    if Requests[ "ID" ] == "utilityrootbutton.caption" then
        return "ベースウェア機能"
    end
    
    -- 設定
    if Requests[ "ID" ] == "configurationrootbutton.caption" then
        return "ベースウェア設定"
    end
    
    --------------------------------------------------------------------
    
    -- ゴースト切り替え
    if Requests[ "ID" ] == "ghostrootbutton.caption" then
        return "切り替え"
    end
    
    -- 他のゴーストを呼ぶ
    if Requests[ "ID" ] == "callghostrootbutton.caption" then
        return "なかまを呼ぶ"
    end
    
    -- シェル
    if Requests[ "ID" ] == "shellrootbutton.caption" then
        return "クローゼット"
    end
    
    -- 着せ替え
    if Requests[ "ID" ] == "dressuprootbutton.caption" then
        return "ドレスルーム"
    end
    
    -- バルーン
    if Requests[ "ID" ] == "balloonrootbutton.caption" then
        return "バルーン"
    end

    
    ---- {{{
    ---- -- 最近使ったもの
    ---- {{{
    ---- ゴーストに切り替え
    --if Requests[ "ID" ] == "ghosthistorybutton.caption" then
    --    return "切り替え"
    --end
    ---- }}}
    ---- {{{
    ---- 他のゴーストを呼ぶ
    --if Requests[ "ID" ] == "callghosthistorybutton.caption" then
    --    return "仲間を呼ぶ"
    --end
    ---- }}}
    ---- {{{
    ---- バルーン
    --if Requests[ "ID" ] == "balloonhistorybutton.caption" then
    --    return "吹き出し"
    --end
    ---- }}}
    
    -- ヘッドライン
    -- if Requests[ "ID" ] == "headlinesensehistorybutton.caption" then
    --     return "-"
    -- end
    if Requests[ "ID" ] == "headlinesensehistorybutton.visible" then
        return "0"
    end
    -- プラグイン
    if Requests[ "ID" ] == "pluginhistorybutton.caption" then
        return "道具箱"
    end
    ---- }}}
    --------------------------------------------------------------------
    ---- {{{
    ---- 情報
    --if Requests[ "ID" ] == "inforootbutton.caption" then
    --    return "Other Infomation"
    --end
    ---- }}}
    ---- {{{
    ----------------------------------------------------------------------
    -- SSPについて
    if Requests[ "ID" ] == "firststaffbutton.caption" then
        return "SSPの情報"
    end
    -- 取扱説明書
    if Requests[ "ID" ] == "readmebutton.caption" then
        return "飢我 -ガガ- 取扱説明書"
    end
    -- 説明書
    if Requests[ "ID" ] == "helpbutton.caption" then
        return "SSPの取扱説明書"
    end
    ----------------------------------------------------------------------
    
    -- AIグラフ
    if Requests[ "ID" ] == "aistatebutton.caption" then
        return "心を覗いてみる"
    end
    
    -- 使用頻度表示
    if Requests[ "ID" ] == "rateofusebutton.caption" then
        return "秒刊ゴーストランキング"
    end
    ---- {{{
    ---- システム情報を書き出し
    --if Requests[ "ID" ] == "systeminfobutton.caption" then
    --    return "システム情報を書き出し"
    --end
    ---- }}}
    ----------------------------------------------------------------------
    ---- }}}
    
    -- アイコン化
    if Requests[ "ID" ] == "hidebutton.caption" then
        return "ちょっと用事"
    end
    
    --------------------------------------------------------------------
    
    -- 終了
    if Requests[ "ID" ] == "closebutton.caption" then
        return "終了"
    end
    
    -- 全て終了
    if Requests[ "ID" ] == "quitbutton.caption" then
        return "全て終了"
    end
    -- }}}
    -- {{{
    -- # kero メニュー
    -- ## おすすめ
    if Requests[ "ID" ] == "kero.recommendbuttoncaption" then
        return "作業の資料"
    end
    -- ## おすすめの中身
    if Requests[ "ID" ] == "kero.recommendsites" then
        -- local aa = "項目名" .. string.char(1) .. "移行先URL" .. string.char(1) .. "サムネ用URL" .. string.char(1) .. "script:aiueo" .. string.char(2)
        local aa = "ヨシムラ・キャブレターセッティング" .. string.char(1) 
        .. "https://www.yoshimura-jp.com/products/engine/setting" .. string.char(1) 
        .. "https://www.yoshimura-jp.com/wp/wp-content/uploads/2020/02/setting_13.gif" .. string.char(1) 
        .. "\\0\\s[218]お世話になってます。" .. string.char(2)

        .. "電工ベンチの使い方" .. string.char(1) 
        .. "https://www.amon.jp/diy/amontown/led-school/grader2/?tpl=lesson06" .. string.char(1) 
        .. "https://www.amon.jp/diy/amontown/led-school/grader2/images/lesson6/l6-cont6-detail8.png" .. string.char(1) 
        .. "\\1\\s[217]慣れれば便利だよなぁ。 ペンチでかしめるの、緩かったし。" .. string.char(2)

        return aa
    end
    -- }}}
    -- {{{
    -- # p2 メニュー
    -- ## おすすめ
    if Requests[ "ID" ] == "char2.recommendbuttoncaption" then
        return "与えられた部屋"
    end
    -- ## おすすめの中身
    if Requests[ "ID" ] == "char2.recommendsites" then
        -- local aa = "項目名" .. string.char(1) .. "移行先URL" .. string.char(1) .. "サムネ用URL" .. string.char(1) .. "script:aiueo" .. string.char(2)
    end
    -- }}}
    -- {{{
    -- # p3 メニュー
    -- \0と同じメニューを追加する。
    if Requests[ "ID" ] == "char3.popupmenu.type" then
        return "0"
    end
    -- }}}

    -- 最後は派手に散ろうぜ!!
    -- {{{
    if Requests[ "ID" ] == "OnVanishSelected" then
        return "\\p3\\s[90001]了解!自爆する!!\\0\\s[129]え!?\\1\\s[213]は!?\\p2\\s[66]ちょっ!?"
    end
    -- }}}

    -- 起動ランキング プロデューサーさん!何位ですよ何位!
    -- {{{
    if Requests[ "ID" ] == "rateofusegraph" then
        for k, v in pairs( Requests ) do
            -- Referenceから始まる要素のみ引っ張る。
            if string.find( k , "^" .. "Reference" ) ~= nil then

                -- バイト値1で分割する。
                local res = {}
                for part in string.gmatch( v , "([^" .. string.char(1) .. "]+)" ) do
                    table.insert( res , part)
                end
                if res[1] == "餓我 -ガガ-" then
                    local a = k:gsub( "^Reference" , "" ) 
                    Ranking = tonumber( a ) + 1
                end

                -- if Ranking ~= nil then
                --     print( "現在のランキング : " , Ranking )
                -- end
            end
        end
    end
    -- }}}

    -- AIグラフ \0好感度 \1好感度 \2好感度
    -- {{{
    if Requests[ "ID" ] == "getaistate" then
        local aa = "100,100,100,100,100,100" .. string.char(1) .. "未実装,未実装,未実装,未実装,未実装,未実装" .. string.char(1) ..  "0,0,0,0,0,0" ..  string.char(1) ..  "100,100,100,100,100,100"
        return aa
    end
    -- }}}

    -- ネットワーク更新
    -- {{{
    if Requests[ "ID" ] == "OnUpdateComplete" then
        if Requests[ "Reference0" ] == "none" then
            return "更新なし。"
        end
        if Requests[ "Reference0" ] == "changed" then
            return "更新完了やで。"
        end
    end
    -- }}}

    -- ネットワーク更新 開始
    -- {{{
    if Requests[ "ID" ] == "OnUpdateBegin" and Requests[ 'Reference0' ] == "餓我 -ガガ-" then
        -- 最後に手動更新した時期を残す。
        OnlineUpdate=os.date( "%Y-%m-%d" )
    end
    -- }}}


    return nil
end
























