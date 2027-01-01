// Runs Luau files one after another in one state: the pretend title, the script, the checks. Built against Luau's own source, see docs/TESTING.md.
#include "lua.h"
#include "lualib.h"
#include "luacode.h"
#include <fstream>
#include <sstream>
#include <iostream>
#include <cstdlib>
int main(int c,char**v){ lua_State*L=luaL_newstate(); luaL_openlibs(L);
 for(int i=1;i<c;i++){ std::ifstream f(v[i]); std::stringstream s; s<<f.rdbuf(); std::string t=s.str(); size_t n; char*b=luau_compile(t.data(),t.size(),nullptr,&n);
  int r=luau_load(L,v[i],b,n,0); free(b); if(!r) r=lua_pcall(L,0,0,0); if(r){ std::cout<<"ERROR "<<lua_tostring(L,-1)<<"\n"; return 1; } }
 return 0; }
