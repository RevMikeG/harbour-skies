.pragma library

function target(index,count,dx,dy,threshold) {
    if(count<2||index<0||index>=count||!isFinite(dx)||!isFinite(dy)||
        !isFinite(threshold)||threshold<=0||Math.abs(dx)<threshold||
        Math.abs(dx)<=Math.abs(dy)*1.5)return -1
    return (index+(dx<0?1:-1)+count)%count
}
