// -I ./include
#include "lua.hpp"
// gcc main.cpp liblua54.a

#include <windows.h>
#include <string>
#include <fstream>
#include <iostream>
#include <regex>


//stringstream
#include <iomanip>
using namespace std;

//std::filesystem::
#include <filesystem>

// https://github.com/nlohmann/json/releases
#include "nlohmann/json.hpp"
using json = nlohmann::json;

// #define Debug
typedef void*   HGLOBAL;
// char*           Directory;
static string   Directory;
FILE*           ConsoleWindow;

// 1 = SHIORI , 2 = PLUGIN , 3 SAORI
static int TYPE = 0;
// Requestsの返答を格納する。
char* resBuf;

static lua_State *L;

// Lua から C への情報共有変数
static int FLAG_DEBUG_WINDOW    = 0;
static int FLAG_PRINT_REQUEST   = 0;
static int FLAG_PRINT_RESULT    = 0;


//{{{
std::string UTF8toSjis(std::string srcUTF8) {
	//Unicodeへ変換後の文字列長を得る
	int lenghtUnicode = MultiByteToWideChar(CP_UTF8, 0, srcUTF8.c_str(), srcUTF8.size() + 1, NULL, 0);

	//必要な分だけUnicode文字列のバッファを確保
	wchar_t* bufUnicode = new wchar_t[lenghtUnicode];

	//UTF8からUnicodeへ変換
	MultiByteToWideChar(CP_UTF8, 0, srcUTF8.c_str(), srcUTF8.size() + 1, bufUnicode, lenghtUnicode);

	//ShiftJISへ変換後の文字列長を得る
	int lengthSJis = WideCharToMultiByte(CP_THREAD_ACP, 0, bufUnicode, -1, NULL, 0, NULL, NULL);

	//必要な分だけShiftJIS文字列のバッファを確保
	char* bufShiftJis = new char[lengthSJis];

	//UnicodeからShiftJISへ変換
	WideCharToMultiByte(CP_THREAD_ACP, 0, bufUnicode, lenghtUnicode + 1, bufShiftJis, lengthSJis, NULL, NULL);

	std::string strSJis(bufShiftJis);

	delete bufUnicode;
	delete bufShiftJis;

	return strSJis;
}
//}}}

// SHIORI の名前やバージョンを返す。
//{{{
int information( lua_State *L ) {
    lua_pushstring(  L, "genseki" );
    lua_pushstring(  L, "0.0.1" );
    lua_pushstring(  L, "ambergon" );
    return 3;
}
//}}}


// // LUA側から呼び出す関数を用意しておく。
// キー入力をする。
//{{{
int ghostTyping( lua_State *L ) {
    //{{{
    if ( !lua_isnumber( L , 1) ){
        printf( "引数がnumberではない。\n" );
        lua_settop( L , 0 );
        return 0;
    }
    if ( lua_gettop( L ) != 1 ){
        printf( "引数の数がおかしい。。\n" );
        lua_settop( L , 0 );
        return 0;
    }
    //}}}
    int INPUT_KEY = lua_tonumber( L , -1 );
    // printf( "%d\n" , INPUT_KEY );
    // int INPUT_KEY = 26;
    //22lang2/全角
    //26lang1/半角

    //int INPUT_KEY = 145;
    INPUT inputs[2] = {};
    ZeroMemory( inputs , sizeof( inputs ) );

    // 省略でKEYDOWNか。
    // KEYUPするまで押したままか。
    inputs[0].type = INPUT_KEYBOARD;
    inputs[0].ki.wVk = INPUT_KEY;

    //inputs[1].type = INPUT_KEYBOARD;
    //inputs[1].ki.wVk = VK_D;
    //inputs[1].ki.dwFlags = KEYEVENTF_KEYUP;

    inputs[1].type = INPUT_KEYBOARD;
    inputs[1].ki.wVk = INPUT_KEY;
    inputs[1].ki.dwFlags = KEYEVENTF_KEYUP;

    UINT uSent = SendInput(ARRAYSIZE(inputs), inputs, sizeof(INPUT));
    return 0;
}

//}}}


// // ClipBoard書き込み実装する。
// UTF-8文字列を受け取ってクリップボードにセットする。
//{{{
int copyUtf8ToClipboard( lua_State *L ) {
    // const string text  = lua_tostring( L , 1 ).c_str();
    //{{{
    if ( !lua_isstring( L , 1) ){
        printf( "引数がstringではない。\n" );
        lua_settop( L , 0 );
        return 0;
    }
    if ( lua_gettop( L ) != 1 ){
        printf( "引数の数がおかしい。。\n" );
        lua_settop( L , 0 );
        return 0;
    }
    //}}}
    const char *utf8Text  = lua_tostring( L , 1 );
    lua_pop( L, 1 ); 
    // , const char *utf8Text
    // return 0;
    // char a[] = "あいうえお";
    // copyUtf8ToClipboard( a );
    

    // UTF-8からUTF-16への変換に必要なバッファサイズを取得
    int wideCharLen = MultiByteToWideChar(CP_UTF8, 0, utf8Text, -1, NULL, 0);
    if (wideCharLen == 0) {
        fprintf(stderr, "MultiByteToWideChar failed\n");
        return 0 ;
    }

    // メモリを確保
    HGLOBAL hMem = GlobalAlloc(GMEM_MOVEABLE, wideCharLen * sizeof(wchar_t));
    if (!hMem) {
        fprintf(stderr, "GlobalAlloc failed\n");
        return 0 ;
    }

    // メモリをロック
    wchar_t *pMem = (wchar_t *)GlobalLock(hMem);
    if (!pMem) {
        fprintf(stderr, "GlobalLock failed\n");
        GlobalFree(hMem);
        return 0 ;
    }
    // UTF-16に変換と書き込み
    if (MultiByteToWideChar( CP_UTF8 , 0 , utf8Text , -1 , pMem , wideCharLen ) == 0 ) {
        fprintf(stderr, "MultiByteToWideChar failed\n");
        GlobalUnlock(hMem);
        GlobalFree(hMem);
        return 0 ;
    }
    GlobalUnlock(hMem);

    // クリップボードを開いてデータをセット
    if (!OpenClipboard(NULL)) {
        fprintf(stderr, "OpenClipboard failed\n");
        GlobalFree(hMem);
        return 0 ;
    }
    EmptyClipboard();
    SetClipboardData(CF_UNICODETEXT, hMem);
    CloseClipboard();

    // メモリはクリップボードが管理するので解放する必要はない。
    return 0 ;
}
//}}}



static int Mouse_X = 0;
static int Mouse_Y = 0;
//{{{
int ghostMouseSave( lua_State *L ) {
    // POINT構造体を使ってマウスの位置を格納する
    POINT p;
    // GetCursorPos関数を使ってマウスの現在位置を取得
    if (GetCursorPos(&p)) {
        // std::cout << "Mouse Position: (" << p.x << ", " << p.y << ")\n";
        Mouse_X = p.x;
        Mouse_Y = p.y;
    } else {
        std::cerr << "Failed to get mouse position.\n";
    }
    return 0;
}

//}}}
//{{{
int ghostMouseLoad( lua_State *L ) {
    if ( Mouse_X == 0 && Mouse_Y == 0 ){
        return 0;
    }
    // マウスを指定した座標に移動
    if (SetCursorPos( Mouse_X , Mouse_Y )) {
        // std::cout << "Mouse moved to: (" << x << ", " << y << ")\n";
    } else {
        std::cerr << "Failed to move mouse.\n";
    }
    return 0;
}

//}}}
//{{{
int ghostMouseMove( lua_State *L ) {
    int x = 0;
    int y = 0;
    // POINT構造体を使ってマウスの位置を格納する
    POINT p;
    // GetCursorPos関数を使ってマウスの現在位置を取得
    if (GetCursorPos(&p)) {
        // std::cout << "Mouse Position: (" << p.x << ", " << p.y << ")\n";
        x = 0 + p.x;
        y = 0 + p.y;
    } else {
        std::cerr << "Failed to get mouse position.\n";
    }
    if ( lua_isnumber( L , 1 ) == 1 ){ x = x + lua_tointeger( L , 1 ); }
    if ( lua_isnumber( L , 2 ) == 1 ){ y = y + lua_tointeger( L , 2 ); }
    lua_pop( L , 2 );
    if (SetCursorPos( x , y )) {
    }
    return 0;
}

//}}}


// JSON値をLuaスタックにpushする再帰関数
//{{{
static void pushJsonValue(lua_State* L, const json& value) {
    if (value.is_string()) {
        lua_pushstring(L, value.get<std::string>().c_str());
    } else if (value.is_boolean()) {
        lua_pushboolean(L, value.get<bool>());
    } else if (value.is_number_integer()) {
        lua_pushinteger(L, value.get<lua_Integer>());
    } else if (value.is_number_float()) {
        lua_pushnumber(L, value.get<lua_Number>());
    } else if (value.is_null()) {
        lua_pushnil(L);
    } else if (value.is_array()) {
        // 配列 → Luaの1始まりインデックステーブル
        lua_newtable(L);
        int idx = 1;
        for (const auto& elem : value) {
            // 再帰的に値をpush
            pushJsonValue(L, elem);
            lua_rawseti(L, -2, idx++);
        }
    } else if (value.is_object()) {
        // オブジェクト → Luaのキー付きテーブル
        lua_newtable(L);
        for (auto& [key, val] : value.items()) {
            // 再帰的に値をpush
            pushJsonValue(L, val);
            lua_setfield(L, -2, key.c_str());
        }
    } else {
        lua_pushnil(L);
    }
}
//}}}
//{{{
int jsonDecode(lua_State* L) {
    const char* text = luaL_checkstring(L, 1);
    json j = json::parse(text);
    // トップレベルがobjectでもarrayでも対応
    pushJsonValue(L, j);

    return 1;
}
//}}}

// LUA 側からCの関数を呼ぶために関数名を登録する。
// 小文字でも問題ない。
//{{{
void AddLuaRegister() {
    lua_register( L , "information"     , &information); 

    lua_register( L , "ghostTyping"     , &ghostTyping    ); 
    lua_register( L , "ghostMouseSave"  , &ghostMouseSave ); 
    lua_register( L , "ghostMouseLoad"  , &ghostMouseLoad ); 
    lua_register( L , "ghostMouseMove"  , &ghostMouseMove ); 
    lua_register( L , "setClipBoard"    , &copyUtf8ToClipboard); 
    lua_register( L , "jsonDecode"      , &jsonDecode ); 

}
//}}}

// 指定したディレクトリのLua拡張子をすべて実行する。
// directoryPath -> UTF-8
//{{{
bool ReadLuaFiles( lua_State* L, const string& directoryPath ) {
    bool f = false;
    try {
        
        // *.stone を検索し、あれば読み込む。
        //{{{
        if ( !f ){
            for (const auto& entry : std::filesystem::directory_iterator(directoryPath)) {

                // printf( "%s\n" , entry.path().string().c_str() );
                // luac でコンパイルしたバイトコードは一つのファイルにまとめられるので単一でよい。
                if (entry.is_regular_file() && entry.path().extension() == ".stone") {

                    // .luaファイルを実行する
                    std::string filePath = entry.path().string();
                    // luaL_dofile で実行するファイル名 は shift-jisで行う必要がある。
                    // これは使用しているコンソールに依存する。
                    if ( luaL_dofile ( L , UTF8toSjis( filePath ).c_str() ) != LUA_OK ) {
                        std::cerr << "Failed to execute file: " << filePath << std::endl;
                        std::cerr << "Error: " << lua_tostring(L, -1) << std::endl;
                        lua_pop(L, 1); 
                    } else {
                        printf( "Mode : byte code  \n" );
                        printf( "load : %s \n" , filePath.c_str() );
                        f = true;
                    }
                }
            }
        }
        //}}}
        
        // *.luaを検索して読み込む。
        //{{{
        if ( !f ){
            // ディレクトリを走査する。これはUTF-8である必要がある。
            for (const auto& entry : std::filesystem::directory_iterator(directoryPath)) {
                if (entry.is_regular_file() && entry.path().extension() == ".lua") {

                    // .luaファイルを実行する
                    std::string filePath = entry.path().string();
                    // luaL_dofile で実行するファイル名 は shift-jisで行う必要がある。
                    // これは使用しているコンソールに依存する。
                    if ( luaL_dofile ( L , UTF8toSjis( filePath ).c_str() ) != LUA_OK ) {
                        std::cerr << "Failed to execute file: " << filePath << std::endl;
                        std::cerr << "Error: " << lua_tostring(L, -1) << std::endl;
                        lua_pop(L, 1); 
                    } else {
                        printf( "load : %s \n" , filePath.c_str() );
                        f = true;
                    }
                }
            }
        }
        // }}}
        
        // 読み込めてなかったらキャンセル。
        //{{{
        if ( !f ){
            return f;
        }
        //}}}
        
        // C -> Lua -> C 関数一覧を使用可能に。
        AddLuaRegister();

        // 初期化
        lua_getglobal( L , "INIT" );
        lua_pushstring( L , Directory.c_str() );
        lua_call( L , 1 , 3 );

        //// 読み込み内容を取得
        if ( lua_isnumber( L , 1 ) == 1 ){ FLAG_DEBUG_WINDOW  = lua_tointeger( L , 1 ); }
        if ( lua_isnumber( L , 2 ) == 1 ){ FLAG_PRINT_REQUEST = lua_tointeger( L , 2 ); }
        if ( lua_isnumber( L , 3 ) == 1 ){ FLAG_PRINT_RESULT  = lua_tointeger( L , 3 ); }
        lua_pop( L , 3 );


    } catch (const std::filesystem::filesystem_error& e) {
        std::cerr << "Filesystem error: " << e.what() << std::endl;
    }
    return f;
}


//}}}

//{{{
extern "C" __declspec(dllexport) bool __cdecl loadu(HGLOBAL h, long len){
    // lua を読み込む前にデバッグするなら必要。
    ////{{{
    //AllocConsole();
    ////標準出力(stdout)を新しいコンソールに向ける
    //freopen_s(&ConsoleWindow, "CONOUT$", "w+", stdout);
    ////標準エラー出力(stderr)を新しいコンソールに向ける
    //freopen_s(&ConsoleWindow, "CONOUT$", "w+", stderr);
    ////文字コードをutf-8に変更。
    //system( "chcp 65001 > /nul" );
    ////}}}

    // 格納パスの取得
    //{{{
    char* c = (char*)malloc(sizeof(char) * (len + 1 ));
    memset( c , '\0' , ( len + 1 ));
    memcpy( c , (char*)h , (int)len  );
    GlobalFree( h );
    Directory = c;
    free( c );
    //}}}
    

    // Lua の各種読み込み。
    L = luaL_newstate();
    luaL_openlibs( L );
    bool b = ReadLuaFiles( L , Directory.c_str() );
    // 読み込めていなかったら終了
    //{{{
    if ( !b ) {
        Directory       = "";
        return b;
    }
    //}}}
    
    // デバッグ用ウィンドウの表示
    //{{{
    if ( FLAG_DEBUG_WINDOW != 0 ){
        AllocConsole();
        //標準出力(stdout)を新しいコンソールに向ける
        freopen_s(&ConsoleWindow, "CONOUT$", "w+", stdout);
        //標準エラー出力(stderr)を新しいコンソールに向ける
        freopen_s(&ConsoleWindow, "CONOUT$", "w+", stderr);
        //文字コードをutf-8に変更。
        system( "chcp 65001 > /nul" );
    }
    //}}}

    printf( "DIRECTORY : %s\n" , Directory.c_str() );
    printf( "---------------------------\n" );


    return true;
}



//}}}
//{{{
extern "C" __declspec(dllexport) bool __cdecl unload(void){

    // LUA で終了処理を行う。dbをnullする前に実行する必要がある。
    //{{{
    lua_getglobal( L , "EXIT" );
    lua_call( L , 0 , 0 );
    // if (lua_pcall(L, 0, 0, 0) != LUA_OK) {
    //     std::cerr << "Error running function: " << lua_tostring(L, -1) << std::endl;
    //     lua_pop(L, 1);
    // }
    lua_close(L);
    //}}}

    // free( Directory );
    Directory       = "";

    // デバッグ用ウィンドウを終了
    //{{{
    if ( FLAG_DEBUG_WINDOW != 0 ){
        FreeConsole();
    }
    //}}}
    
    return true;
}


//}}}
//{{{
extern "C" __declspec(dllexport) HGLOBAL __cdecl request(HGLOBAL h, long *len){
    char req[*len+1];
    memset( req , '\0' , *len+1 );
    memcpy( req , (char*)h , *len );

    // // SHIORI or PLUGIN or SAORI
    // c言語側で処理する文字列
    //{{{
    char c_req[*len+1];
    memset( c_req , '\0' , *len+1 );
    memcpy( c_req , (char*)h , *len );

    const char delimiter[] = "\r\n";
    char *start = c_req;
    char *end = NULL;
    int c = 0;

    while ((end = strstr(start, delimiter)) != NULL) {
        // 区切り文字の開始位置を終端文字に置き換える
        *end = '\0';
        // printf("Line: %s\n", start);
        if ( (strcmp( start , "GET SHIORI/3.0" ) == 0 || strcmp( start , "NOTIFY SHIORI/3.0" ) == 0 || strcmp( start , "GET Version SHIORI/2.6" ) == 0 ) && c == 0 ) {
            TYPE = 1;
        } else if ( (strcmp( start , "GET PLUGIN/2.0" ) == 0 || strcmp( start , "NOTIFY PLUGIN/2.0" ) == 0 ) && c == 0 ) {
            TYPE = 2;
        } else if ( (strcmp( start , "EXECUTE SAORI/1.0" ) == 0 || strcmp( start , "GET Version SAORI/1.0" ) == 0 ) && c == 0 ) {
            TYPE = 3;
        } else {
            printf("UNKNOWN DLL\n");
            // printf( "%s\n" , req );
        }
        // 次の行の開始位置に移動
        start = end + strlen(delimiter);
        c++;
        break;
    }
    // 最後の区切り文字以降の残りの部分を処理
    if (*start != '\0') {
        // printf("%s\n", start);
    }
    //}}}
    GlobalFree( h );




    // デバッグ用リクエスト原文を表示
    //{{{
    if ( FLAG_PRINT_REQUEST != 0 ){
        printf( "------------------------[ REQUEST ]---------------------------------\n" );
        printf( "%s\n" , req );
    }
    //}}}
    
    // LUAのRequests関数を呼び、テキストを得る。
    //{{{
    lua_getglobal( L , "REQUEST" );
    lua_pushstring( L , req );

    // luaの関数を実行。
    // lua_call( L , 1 , 1 );
    // lua_pcall は 実行失敗時、エラーを拾える
    // LUAの実行に失敗した場合、luaを介さずにNo Contentを返す。
    //{{{
    if (lua_pcall(L, 1, 1, 0) != LUA_OK) {
        std::cerr << "Error running function: " << lua_tostring(L, -1) << std::endl;
        lua_pop(L, 1);
        
        if ( TYPE == 1 ){
            char res_buf[] = "SHIORI/3.0 204 No Content\r\nCharset: UTF-8\r\n\r\n";
            resBuf = res_buf;
            *len = strlen( resBuf );
            HGLOBAL Result = GlobalAlloc( GPTR , (SIZE_T)(*len) );
            memcpy( Result , (void*)(resBuf) , *len );
            return Result;

        } else if ( TYPE == 2 ){
            char res_buf[] = "PLUGIN/2.0 204 No Content\r\nCharset: UTF-8\r\n\r\n";
            resBuf = res_buf;
            *len = strlen( resBuf );
            HGLOBAL Result = GlobalAlloc( GPTR , (SIZE_T)(*len) );
            memcpy( Result , (void*)(resBuf) , *len );
            return Result;

        } else if ( TYPE == 3 ){
            char res_buf[] = "SAORI/1.0 204 No Content\r\nCharset: UTF-8\r\n\r\n";
            resBuf = res_buf;
            *len = strlen( resBuf );
            HGLOBAL Result = GlobalAlloc( GPTR , (SIZE_T)(*len) );
            memcpy( Result , (void*)(resBuf) , *len );
            return Result;

        // 一応例外として SHIORI No Content
        } else {
            char res_buf[] = "SHIORI/3.0 204 No Content\r\nCharset: UTF-8\r\n\r\n";
            resBuf = res_buf;
            *len = strlen( resBuf );
            HGLOBAL Result = GlobalAlloc( GPTR , (SIZE_T)(*len) );
            memcpy( Result , (void*)(resBuf) , *len );
            return Result;
        }
    }
    //}}}



    // luaの戻り値がnilならば辞書をreloadし、NoContentを返す。
    if ( lua_isnil( L , 1 ) == 1 ) {
        lua_pop(L, 1); 

        // 再読み込み。
        lua_close(L);
        L = luaL_newstate();
        luaL_openlibs( L );
        ReadLuaFiles( L , Directory.c_str() );

        // // NoContent
        // char res_buf[] = "SHIORI/3.0 204 No Content\r\nCharset: UTF-8\r\n\r\n";
        // resBuf = res_buf;
        // *len = strlen( resBuf );
        // HGLOBAL Result = GlobalAlloc( GPTR , (SIZE_T)(*len) );
        // memcpy( Result , (void*)(resBuf) , *len );
        // return Result;

        // NoContent
        lua_getglobal( L , "NoContent" );
        lua_call( L , 0 , 1 );
        string LUA_RESULT = lua_tostring( L , 1 );
        // printf( "%s\n" , LUA_RESULT.c_str() );
        int i = strlen( LUA_RESULT.c_str() );
        char* res_buf;
        res_buf = (char*)calloc( i + 1 , sizeof(char) );
        memcpy( res_buf , LUA_RESULT.c_str() , i );
        resBuf = res_buf;
        lua_pop(L, 1); 

    // Luaからの返答をresBufに格納する。
    } else {
        string LUA_RESULT = lua_tostring( L , 1 );
        int i = strlen( LUA_RESULT.c_str() );
        char* res_buf;
        res_buf = (char*)calloc( i + 1 , sizeof(char) );
        memcpy( res_buf , LUA_RESULT.c_str() , i );
        resBuf = res_buf;
        lua_pop(L, 1); 

    }
    // printf( "%d\n" , lua_gettop( L ) );

    //}}}

    // デバッグ用レスポンスの表示
    //{{{
    if ( FLAG_PRINT_RESULT != 0 ){
        printf( "------------------------[ RESULT ]----------------------------------\n" );
        printf( "%s\n" , resBuf );
    }
    //}}}

    *len = strlen( resBuf );
    HGLOBAL Result = GlobalAlloc( GPTR , (SIZE_T)(*len) );
    memcpy( Result , (void*)(resBuf) , *len );
    return Result;
}
//}}}




// テスト用
//{{{
int main(int argc, char* argv[]) {
    printf( "%s\n" , argv[0] );

    L = luaL_newstate();
    luaL_openlibs(L);


    // この書き方だと、SSP.exeのフォルダの Config.Lua を読み込むことになる。
    // if ( luaL_dofile ( L , "../Config.lua" ) != LUA_OK) {
    //     printf( "load config.lua" );
    // }
    
    // // 動作テスト
    // AddLuaRegister();
    // lua_getglobal( L , "getSeason" );
    // lua_call( L , 0 , 1 );
    // printf( "%s\n" , lua_tostring( L , 1 ));
    // lua_pop( L, 1 ); 

    
    lua_close(L);

    return 0;
}
//}}}












