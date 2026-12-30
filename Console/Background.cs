using System;
using System.Drawing;
using System.Collections.Generic;
public static class MiiBackground {
 public static void Remove(Bitmap image){
  int w=image.Width,h=image.Height;
  var queue=new Queue<Point>();
  var seen=new bool[w,h];
  Action<int,int> visit=(x,y)=>{
   if(x<0||y<0||x>=w||y>=h||seen[x,y])return;
   seen[x,y]=true;
   var c=image.GetPixel(x,y);
   if(c.A>0 && Math.Min(c.R,Math.Min(c.G,c.B))<248)return;
   image.SetPixel(x,y,Color.FromArgb(0,0,0,0));
   queue.Enqueue(new Point(x,y));
  };
  for(int x=0;x<w;x++){visit(x,0);visit(x,h-1);}
  for(int y=0;y<h;y++){visit(0,y);visit(w-1,y);}
  while(queue.Count>0){
   var pt=queue.Dequeue();
   visit(pt.X-1,pt.Y);
   visit(pt.X+1,pt.Y);
   visit(pt.X,pt.Y-1);
   visit(pt.X,pt.Y+1);
  }
 }
}
