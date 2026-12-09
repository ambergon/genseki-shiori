
@REM LUA 5.4.2

@REM USE 32bit gcc

del /q ..\stone.dll
g++ -shared -o ../stone.dll main.cpp -I ./include liblua54.a -static
 
