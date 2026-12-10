.pragma library

function issuedUrl(xml) {
    if(typeof xml!=="string" || !/<(?:[A-Za-z0-9_-]+:)?feed(?:\s|>)/i.test(xml) || !/<\/(?:[A-Za-z0-9_-]+:)?feed\s*>/i.test(xml)) throw Error("Invalid warnings feed");
    var head=xml.split(/<(?:[A-Za-z0-9_-]+:)?entry(?:\s|>)/i)[0];
    var links=head.match(/<(?:[A-Za-z0-9_-]+:)?link\b[^>]*>/gi)||[];
    for(var i=0;i<links.length;i++) {
        var rel=links[i].match(/\brel\s*=\s*(['"])(.*?)\1/i);
        var href=links[i].match(/\bhref\s*=\s*(['"])(.*?)\1/i);
        if(rel&&href&&rel[2]==="related") {
            var url=href[2];
            if(/^https:\/\/data\.hub\.api\.metoffice\.gov\.uk\/nswws\/v1\.1\/objects\/issued\/[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\/?$/i.test(url))return url;
        }
    }
    throw Error("No valid issued warnings link");
}

function ringContains(ring,x,y) {
    var inside=false;
    for(var i=0,j=ring.length-1;i<ring.length;j=i++) {
        var a=ring[j],b=ring[i],dx=b[0]-a[0],dy=b[1]-a[1];
        if(Math.abs(dx*(y-a[1])-dy*(x-a[0]))<1e-9 && x>=Math.min(a[0],b[0])-1e-9&&x<=Math.max(a[0],b[0])+1e-9&&y>=Math.min(a[1],b[1])-1e-9&&y<=Math.max(a[1],b[1])+1e-9)return 2;
        if((a[1]>y)!==(b[1]>y) && x<(b[0]-a[0])*(y-a[1])/(b[1]-a[1])+a[0])inside=!inside;
    }
    return inside?1:0;
}

function contains(g,lon,lat) {
    var polys=g.type==="Polygon"?[g.coordinates]:g.coordinates;
    for(var i=0;i<polys.length;i++){
        var p=polys[i],outer=ringContains(p[0],lon,lat);
        if(!outer)continue;
        if(outer===2)return true;
        var hole=false;
        for(var j=1;j<p.length;j++){var h=ringContains(p[j],lon,lat);if(h===2)return true;if(h===1)hole=true}
        if(!hole)return true;
    }
    return false;
}

function parseTime(t){return typeof t==="string"?Date.parse(t.replace(/T(\d\d:\d\d)Z$/,"T$1:00Z")):NaN}

function parseCollection(data) {
    if(!data||data.type!=="FeatureCollection"||!Array.isArray(data.features))throw Error("Invalid warnings collection");
    var out=[];
    for(var i=0;i<data.features.length;i++){
        var f=data.features[i],p=f&&f.properties,g=f&&f.geometry;
        if(!p)throw Error("Missing warning properties");
        var status=String(p.warningStatus||"").toUpperCase();
        if(status==="EXPIRED"||status==="CANCELLED")continue;
        var level=String(p.warningLevel||"").toUpperCase();
        var from=parseTime(p.validFromDate),to=parseTime(p.validToDate);
        if(["YELLOW","AMBER","RED"].indexOf(level)<0||!isFinite(from)||!isFinite(to)||from>=to||!g||["Polygon","MultiPolygon"].indexOf(g.type)<0||!p.warningId)throw Error("Unrecognised warning format");
        var polys=g.type==="Polygon"?[g.coordinates]:g.coordinates;
        if(!Array.isArray(polys)||!polys.length)throw Error("Missing warning geometry");
        for(var j=0;j<polys.length;j++){
            if(!Array.isArray(polys[j])||!polys[j].length)throw Error("Invalid warning polygon");
            for(var k=0;k<polys[j].length;k++){
                var ring=polys[j][k];
                if(!Array.isArray(ring)||ring.length<4)throw Error("Invalid warning ring");
                for(var n=0;n<ring.length;n++)if(!Array.isArray(ring[n])||typeof ring[n][0]!=="number"||typeof ring[n][1]!=="number"||!isFinite(ring[n][0])||!isFinite(ring[n][1]))throw Error("Invalid warning coordinates");
                if(ring[0][0]!==ring[ring.length-1][0]||ring[0][1]!==ring[ring.length-1][1])throw Error("Unclosed warning ring");
            }
        }
        out.push({id:String(p.warningId),level:level,from:from,to:to,types:Array.isArray(p.weatherType)?p.weatherType.join(" / "):String(p.weatherType||"Severe weather"),headline:String(p.warningHeadline||""),details:String(p.warningFurtherDetails||""),expect:p.whatToExpect||[],action:p.whatShouldIDo||p.whatShouldYouDo||[],areas:p.affectedAreas||[],issued:String(p.modifiedDate||p.issuedDate||""),geometry:g});
    }
    return out;
}

function matching(items,lon,lat,now) {
    return items.filter(function(w){return w.to>now&&contains(w.geometry,lon,lat)}).sort(function(a,b){var rank={RED:3,AMBER:2,YELLOW:1};return rank[b.level]-rank[a.level]||a.from-b.from});
}
