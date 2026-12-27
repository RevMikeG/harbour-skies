const fs=require("fs"),vm=require("vm"),assert=require("assert");
const Retry=vm.createContext({});
vm.runInContext(fs.readFileSync("qml/providers/SecretRetry.js","utf8").replace(/^\.pragma library\s*/,""),Retry);
assert.deepStrictEqual([0,1,2,3,4,5,6,7].map(Retry.delay),[1000,5000,15000,60000,120000,300000,0,0]);
assert(Retry.canRead(true,false,false,true,0,false));
assert(!Retry.canRead(true,true,false,true,0,false));
assert(!Retry.canRead(true,false,true,true,0,false));
assert(!Retry.canRead(true,false,false,false,0,true));
assert(!Retry.canRead(false,false,false,true,0,true));
assert(!Retry.canRead(true,false,false,true,6,false));
assert(Retry.canRead(true,false,false,true,6,true));
assert(!Retry.automaticUnlock(0,false));
assert(Retry.automaticUnlock(1,false));
assert(!Retry.automaticUnlock(1,true));
assert(!Retry.automaticUnlock(2,false));

// Execute the actual recovery functions from each provider with a simulated
// application state and Secrets service; no real credentials are used.
function block(source, marker) {
    const offset=source.indexOf(marker);
    assert(offset>=0, "missing "+marker);
    const start=source.indexOf("{",offset);
    let depth=1,end=start+1;
    while(depth && end<source.length) {
        if(source[end]==="{") depth++;
        if(source[end]==="}") depth--;
        end++;
    }
    assert(!depth);
    return source.slice(offset,end);
}
for(const [file,id,slot] of [["OpenMeteo","provider","forecast"],["Warnings","service","warnings"]]) {
    const s=fs.readFileSync("qml/providers/"+file+".qml","utf8");
    const calls=[];
    const timer={running:false,interval:0,start(){this.running=true},stop(){this.running=false}};
    const state={Retry,Qt:{ApplicationActive:1,application:{state:0}},keyStored:true,keyBusy:false,keyEditing:false,keyFailures:0,keyInteractiveUsed:false,keyRecoveryPending:true,keyRetry:timer,skiesPlatform:{readKey:(...args)=>calls.push(args)}};
    const c=vm.createContext(state);
    for(const marker of ["function recoverKey(","function scheduleKeyRecovery(","function beginKeyEdit(","function endKeyEdit("]) vm.runInContext(block(s,marker),c);
    state[id]=state;
    const trigger=s.match(/onTriggered:\s*\w+\.recoverKey\([^\n]+/)[0].replace(/^onTriggered:\s*/,"");
    function tick(){assert(timer.running);timer.running=false;vm.runInContext(trigger,c)}
    // Startup while inactive may not read or schedule until foreground.
    state.scheduleKeyRecovery();assert(!timer.running);
    state.Qt.application.state=1;state.scheduleKeyRecovery();assert(timer.running);assert.equal(timer.interval,1000);
    tick();assert.deepStrictEqual(calls,[[slot,false]]);assert(state.keyBusy);
    // No duplicate request while previous call is still pending.
    state.scheduleKeyRecovery();assert(!timer.running);
    // A failed silent read is followed by exactly one interactive read.
    state.keyBusy=false;state.keyFailures=1;state.scheduleKeyRecovery();assert.equal(timer.interval,5000);
    state.beginKeyEdit();assert(!timer.running);
    state.endKeyEdit();tick();assert.deepStrictEqual(calls,[[slot,false],[slot,true]]);assert(state.keyInteractiveUsed);
    state.keyBusy=false;state.keyFailures=2;state.scheduleKeyRecovery();tick();assert.deepStrictEqual(calls[2],[slot,false]);
    // No unbounded recovery or retry after a successful read.
    state.keyBusy=false;state.keyFailures=6;state.scheduleKeyRecovery();assert(!timer.running);
    state.recoverKey(true);assert.deepStrictEqual(calls[3],[slot,true]);
    state.keyBusy=false;state.keyRecoveryPending=false;state.keyFailures=0;state.scheduleKeyRecovery();assert(!timer.running);
    assert(s.includes("keyRecoveryPending&&keyStored&&next"));
    assert(s.includes("else if(keyStored){keyRecoveryPending=true;scheduleKeyRecovery()}"));
    assert(s.includes("if("+id+".keyRecoveryPending)"+id+".scheduleKeyRecovery()"));
}
const cpp=fs.readFileSync("src/platform.h","utf8");assert(cpp.includes("interactive ? SecretManager::SystemInteraction : SecretManager::PreventInteraction"));
console.log("Secrets recovery policy and both provider startup fixtures passed");
