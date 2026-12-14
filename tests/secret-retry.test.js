const fs=require("fs"),vm=require("vm"),assert=require("assert");
const c=vm.createContext({});vm.runInContext(fs.readFileSync("qml/providers/SecretRetry.js","utf8").replace(/^\.pragma library\s*/,""),c);
assert.deepStrictEqual([0,1,2,3,4,5,6,7].map(c.delay),[0,5000,15000,60000,120000,300000,0,0]);
assert(c.canRead(true,false,false,true,0,false));
assert(!c.canRead(true,true,false,true,0,false));
assert(!c.canRead(true,false,true,true,0,false));
assert(!c.canRead(true,false,false,false,0,true));
assert(!c.canRead(false,false,false,true,0,true));
assert(!c.canRead(true,false,false,true,6,false));
assert(c.canRead(true,false,false,true,6,true));
for(const file of ["OpenMeteo","Warnings"]){const s=fs.readFileSync("qml/providers/"+file+".qml","utf8");assert(s.includes("keyRecoveryPending&&keyStored&&next"));assert(s.includes("keyRetry.stop()"));assert(s.includes("recoverKey(false)"));}
const cpp=fs.readFileSync("src/platform.h","utf8");assert(cpp.includes("interactive ? SecretManager::SystemInteraction : SecretManager::PreventInteraction"));
console.log("Secrets recovery policy fixtures passed");
