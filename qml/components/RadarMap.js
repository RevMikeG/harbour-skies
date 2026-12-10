.pragma library

function project(lon,lat){lat=Math.max(-85.05112878,Math.min(85.05112878,lat));var s=Math.sin(lat*Math.PI/180);return {x:(lon+180)/360,y:Math.max(0,Math.min(1,0.5-Math.log((1+s)/(1-s))/(4*Math.PI)))}}

function wrap(x){return ((x%1)+1)%1}

function tiles(cx,cy,z,size,w,h){var n=Math.pow(2,z),world=n*size,left=cx*world-w/2,top=cy*world-h/2,result=[];for(var y=Math.max(0,Math.floor(top/size));y<=Math.min(n-1,Math.ceil((top+h)/size)-1);y++)for(var x=Math.floor(left/size);x<Math.ceil((left+w)/size);x++)result.push({x:((x%n)+n)%n,y:y,px:x*size-left,py:y*size-top});return result}

function point(lon,lat,cx,cy,z,size,w,h){var p=project(lon,lat),dx=p.x-cx;dx-=Math.round(dx);var world=Math.pow(2,z)*size;return {x:w/2+dx*world,y:h/2+(p.y-cy)*world}}

function manifest(data,now){if(!data||data.host!=="https://tilecache.rainviewer.com"||!data.radar||!Array.isArray(data.radar.past))throw Error("Invalid radar response");var frames=[],seen={};for(var i=0;i<data.radar.past.length;i++){var f=data.radar.past[i];if(typeof f.time!=="number"||!isFinite(f.time)||f.time*1000>now+300000||!/^\/v2\/radar\/[A-Za-z0-9_-]+$/.test(f.path)||seen[f.time])continue;seen[f.time]=true;frames.push({time:f.time,path:f.path})}frames.sort(function(a,b){return a.time-b.time});if(!frames.length)throw Error("No radar frames available");return frames.slice(-13)}

function radarUrl(frame,z,x,y){return "https://tilecache.rainviewer.com"+frame.path+"/256/"+z+"/"+x+"/"+y+"/2/0_0.png"}

function coverageUrl(z,x,y){return "https://tilecache.rainviewer.com/v2/coverage/0/256/"+z+"/"+x+"/"+y+"/0/0_0.png"}
