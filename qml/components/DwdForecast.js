.pragma library

// DWD's hourly ICON-EU accumulation; never treat model output as observed radar.
var layer = "Icon-eu_reg00625_fd_sl_TOTPREC01H"
var style = "icon-eu_reg00625_fd_sl_totprec01h_lawa"
var endpoint = "https://maps.dwd.de/geoserver/dwd/wms"
var capabilitiesUrl = endpoint + "?service=WMS&version=1.3.0&request=GetCapabilities"
var halfWorld = 20037508.342789244
var hour = 3600000

function attr(tag, name) {
    var m = new RegExp("\\b" + name + "\\s*=\\s*[\"']([^\"']+)[\"']", "i").exec(tag)
    return m ? m[1] : ""
}
function manifest(xml, now) {
    if (typeof xml !== "string" || xml.length > 5000000) throw Error("Invalid DWD response")
    var name = /<(?:\w+:)?Name>\s*(?:dwd:)?Icon-eu_reg00625_fd_sl_TOTPREC01H\s*<\/(?:\w+:)?Name>/i.exec(xml)
    if (!name) throw Error("DWD forecast layer unavailable")
    var rest = xml.slice(name.index + name[0].length)
    var end = /<\/(?:\w+:)?Layer\s*>/i.exec(rest)
    if (!end) throw Error("Invalid DWD layer")
    var dims = /<(?:\w+:)?Dimension\b([^>]*)>([^<]*)<\/(?:\w+:)?Dimension\s*>/gi
    var m, time = "", reference = "", runs = ""
    while ((m = dims.exec(rest.slice(0,end.index))) !== null) {
        var n = attr(m[1],"name").toLowerCase()
        if (n === "time") time = m[2].trim()
        if (n === "reference_time") {reference = attr(m[1],"default"); runs = m[2].trim()}
    }
    var run = Date.parse(reference)
    if (!isFinite(run) || run > now || now-run > 18*hour || runs.split(",").map(function(s){return Date.parse(s.trim())}).indexOf(run)<0)
        throw Error("DWD model run unavailable or stale")
    var frames=[], seen={}
    function add(t) {
        if (!isFinite(t) || t <= now || t <= run || t > now+24*hour || t > run+78*hour || t%hour!==0 || seen[t]) return
        seen[t]=true
        frames.push({kind:"forecast",time:t/1000,run:run/1000})
    }
    var chunks=time.split(",")
    for(var i=0;i<chunks.length;i++) {
        var parts=chunks[i].trim().split("/")
        if(parts.length===1) add(Date.parse(parts[0]))
        else if(parts.length===3 && parts[2]==="PT1H") {
            var first=Date.parse(parts[0]), last=Date.parse(parts[1])
            if(!isFinite(first)||!isFinite(last)||last<first||first%hour!==0)continue
            for(var t=Math.max(first,Math.floor(now/hour)*hour+hour,run+hour);t<=Math.min(last,now+24*hour,run+78*hour);t+=hour)add(t)
        }
    }
    frames.sort(function(a,b){return a.time-b.time})
    if(!frames.length)throw Error("No future DWD frames available")
    return frames
}

function mercY(lat) {
    var s=Math.sin(lat*Math.PI/180)
    return 0.5-Math.log((1+s)/(1-s))/(4*Math.PI)
}
// Conservative published ICON-EU European distribution domain. Do not
// represent outside-domain transparent pixels as dry weather.
function viewport(cx,cy,world,w,h) {
    if(!isFinite(world)||world<=0||w<=0||h<=0)return null
    var left=cx-w/(2*world), top=cy-h/(2*world)
    var right=left+w/world, bottom=top+h/world
    var x0=Math.max(left,(-23.5+180)/360), x1=Math.min(right,(45+180)/360)
    var y0=Math.max(top,mercY(70.5)), y1=Math.min(bottom,mercY(29.5))
    if(x1<=x0||y1<=y0)return null
    var rw=(x1-x0)*world,rh=(y1-y0)*world
    if(rw<1||rh<1)return null
    var scale=Math.min(1,1024/Math.max(rw,rh))
    return {x:(x0-left)*world,y:(y0-top)*world,w:rw,h:rh,
        width:Math.max(1,Math.round(rw*scale)),height:Math.max(1,Math.round(rh*scale)),
        partial:x0>left+1e-10||x1<right-1e-10||y0>top+1e-10||y1<bottom-1e-10,
        bbox:[(2*x0-1)*halfWorld,(1-2*y1)*halfWorld,(2*x1-1)*halfWorld,(1-2*y0)*halfWorld].map(function(v){return v.toFixed(2)}).join(",")}
}
function mapUrl(frame,view) {
    if(!frame||frame.kind!=="forecast"||!view)return ""
    var params={service:"WMS",version:"1.1.1",request:"GetMap",layers:layer,styles:style,
        srs:"EPSG:3857",bbox:view.bbox,width:view.width,height:view.height,format:"image/png",
        transparent:"true",time:new Date(frame.time*1000).toISOString(),
        dim_reference_time:new Date(frame.run*1000).toISOString()}
    return endpoint+"?"+Object.keys(params).map(function(k){return k+"="+encodeURIComponent(params[k])}).join("&")
}

var nativeColours=["#c0c0c0","#fefec0","#fefe5b","#cff200","#a0d625","#36c969","#00d7d7","#00a6dd","#0000fe","#9730c2","#d926c7","#fe0000","#a00000","#606060"]
var forecastColours=["#78c9f5","#2689e6","#32bd65","#eedc32","#ff9d21","#e93838","#ad42db"]
var levels=["0.1","2","5","10","15","20","25","30","40","60","80","100","130","160"]
function rgb(hex) {
    return "vec3("+[1,3,5].map(function(i){return (parseInt(hex.slice(i,i+2),16)/255).toFixed(6)}).join(",")+")"
}
// The WMS PNG uses the legend's discrete colours. Preserve alpha, never
// invent intensities by interpolating colours before classification.
function shader() {
    var s="varying highp vec2 qt_TexCoord0; uniform sampler2D source; uniform lowp float qt_Opacity; void main() { highp vec4 c=texture2D(source,qt_TexCoord0); highp vec3 p=c.rgb/max(c.a,0.001); highp vec3 outc=p; "
    for(var i=0;i<nativeColours.length;i++)
        s+=(i?"else ":"")+"if(distance(p,"+rgb(nativeColours[i])+") < 0.025) outc="+rgb(forecastColours[Math.min(i,6)])+"; "
    return s+"gl_FragColor=vec4(outc*c.a,c.a)*qt_Opacity; }"
}


// Retain a loaded frame only for the same geographic viewport. A pending
// frame may replace it only if it is still the selected request.
function viewportKey(view) {
    return view ? JSON.stringify([view.bbox,view.width,view.height,view.x,view.y,view.w,view.h]) : ""
}
function canDisplay(slot,key,readyStatus) {
    return !!slot && !!key && slot.viewKey===key && !!slot.sourceUrl &&
        !!slot.frameData && slot.imageStatus===readyStatus
}
function matchesRequest(slot,key,url) {
    return !!slot && !!key && !!url && slot.viewKey===key && slot.sourceUrl===url
}
