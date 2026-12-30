using System;
using System.IO;
using System.Drawing;
using System.Drawing.Imaging;
using System.Net;
using System.Collections.Generic;

internal static class Portrait {
 static readonly object gate=new object();
 static readonly Dictionary<string,DateTime> failures=new Dictionary<string,DateTime>();
 public static Bitmap Load(string folder,string key){
  string path=Path.Combine(folder,key+".png");
  lock(gate){
   if(File.Exists(path)){
    using(var cached=new Bitmap(path)){
     if(cached.Width>512 || cached.Height>512)throw new FormatException();
     var copy=new Bitmap(cached);
     if(copy.GetPixel(0,0).A!=0)MiiBackground.Remove(copy);
     return copy;
    }
   }
   if(!File.Exists(Path.Combine(folder,"online-v2.enabled")))throw new FileNotFoundException();
   DateTime retry;
   if(failures.TryGetValue(key,out retry) && DateTime.UtcNow<retry)throw new IOException();
   try{
    using(var source=Fetch(key)){
     var result=Crop(source);
     string temp=Path.Combine(folder,Guid.NewGuid().ToString("N")+".tmp");
     try{
      result.Save(temp,ImageFormat.Png);
      File.Move(temp,path);
     }catch(IOException){}catch(UnauthorizedAccessException){}
     finally{try{File.Delete(temp);}catch(IOException){}catch(UnauthorizedAccessException){}}
     return result;
    }
   }catch{
    if(failures.Count>256)failures.Clear();
    failures[key]=DateTime.UtcNow.AddMinutes(2);
    throw;
   }
  }
 }
 static Bitmap Fetch(string key){
  var request=Activator.CreateInstance(Type.GetTypeFromProgID("WinHttp.WinHttpRequest.5.1"));
  try{
   dynamic http=request;
   http.SetTimeouts(3000,3500,3500,6500);
   http.Open("GET","https://studio.mii.nintendo.com/miis/image.png?data="+key+"&width=270&type=all_body",false);
   http.Option[6]=false;
   http.SetAutoLogonPolicy(2);
   http.SetRequestHeader("Accept","image/png");
   http.Send();
   if(http.Status!=200)throw new IOException("HTTP "+http.Status);
   byte[] bytes=(byte[])http.ResponseBody;
   if(bytes.Length>1048576)throw new InvalidDataException();
   using(var buffer=new MemoryStream(bytes)){
   if(buffer.Length<33 || BitConverter.ToUInt64(bytes,0)!=0x0A1A0A0D474E5089UL ||
    BitConverter.ToUInt32(bytes,16)!=0x0E010000 || BitConverter.ToUInt32(bytes,20)!=0x0E010000)throw new InvalidDataException();
   buffer.Position=0;
   using(var img=new Bitmap(buffer))return new Bitmap(img);
  }
  }finally{System.Runtime.InteropServices.Marshal.FinalReleaseComObject(request);}
 }
 static Bitmap Crop(Bitmap image){
  MiiBackground.Remove(image);
  int x1=image.Width,x2=-1,y1=image.Height,y2=-1;
  for(int y=0;y<image.Height;y++){
   for(int x=0;x<image.Width;x++){
    if(image.GetPixel(x,y).A<20)continue;
    x1=Math.Min(x1,x);
    x2=Math.Max(x2,x);
    y1=Math.Min(y1,y);
    y2=Math.Max(y2,y);
   }
  }
  if(y2<0)throw new InvalidDataException();
  int side=(int)Math.Ceiling(1.1*Math.Max(x2-x1+1,y2-y1+1));
  var result=new Bitmap(side,side);
  using(var g=Graphics.FromImage(result)){
   g.Clear(Color.Transparent);
   g.DrawImageUnscaled(image,(side-x1-x2-1)/2,(side-y1-y2-1)/2);
  }
  return result;
 }
}



