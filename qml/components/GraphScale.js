.pragma library

function graphScale(values,mode) {
    if(mode==="rain")return {low:0,high:100,step:25};
    var nums=values.filter(function(v){return typeof v==="number"&&isFinite(v)});
    if(!nums.length)return null;
    var lo=Math.min.apply(null,nums),hi=Math.max.apply(null,nums);
    if(hi===lo){lo-=1;hi+=1;}
    var rough=(hi-lo)/4, power=Math.pow(10,Math.floor(Math.log(rough)/Math.LN10)), factor=rough/power;
    var step=Math.max(1,(factor<=1?1:factor<=2?2:factor<=5?5:10)*power);
    return {low:Math.floor(lo/step)*step,high:Math.ceil(hi/step)*step,step:step};
}
