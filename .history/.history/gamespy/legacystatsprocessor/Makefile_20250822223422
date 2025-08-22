LUA_CFLAGS?=$(shell pkg-config --cflags lua5.4 2>/dev/null || pkg-config --cflags lua5.3 2>/dev/null || pkg-config --cflags lua5.1 2>/dev/null)
LUA_LIBS?=$(shell pkg-config --libs lua5.4 2>/dev/null || pkg-config --libs lua5.3 2>/dev/null || pkg-config --libs lua5.1 2>/dev/null || echo -llua5.3)

start:
	g++ *.cpp -lmysqlclient $(LUA_LIBS) -Wno-write-strings -fPIC -shared -o ../openspy/modules/legacystatsprocessor.so -I.. $(LUA_CFLAGS) ../common/*.cpp ../common/*.c ../openspy/config.cpp
debug:
	g++ *.cpp -lmysqlclient $(LUA_LIBS) -ggdb -fPIC -shared -o ../openspy/modules/legacystatsprocessor.so -I.. $(LUA_CFLAGS) ../common/*.cpp ../common/*.c ../openspy/config.cpp
