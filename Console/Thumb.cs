using System;
using System.IO;
using System.Drawing.Imaging;
using System.Drawing;
using System.Runtime.InteropServices;
using System.Runtime.InteropServices.ComTypes;
[assembly:System.Reflection.AssemblyVersion("2.2.0.0")]
[ComVisible(true),Guid("B824B49D-22AC-4161-AC8A-9916E8FA3F7F"),InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
public interface InitStream { void Initialize(IStream stream,uint flags); }
[ComVisible(true),Guid("E357FCCD-A995-4576-B01F-234630154E96"),InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
public interface Thumb { void GetThumbnail(uint size,out IntPtr bitmap,out uint alpha); }
[ComVisible(true),Guid("C779DA9F-73BC-41A1-B430-2D15E3794693"),ClassInterface(ClassInterfaceType.None)]
public class MiiThumb:InitStream,Thumb {
 byte[] data;
 public void Initialize(IStream stream,uint flags){
 var buffer=new byte[97];
 var count=Marshal.AllocCoTaskMem(4);
 try{
 stream.Read(buffer,97,count);
 data=new byte[Marshal.ReadInt32(count)];
 Array.Copy(buffer,data,data.Length);
 }finally{Marshal.FreeCoTaskMem(count);}
 }
 public void GetThumbnail(uint size,out IntPtr bitmap,out uint alpha){
 string folder=Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),"MiiIcons");
 using(var img=Portrait.Load(folder,Appearance.Key(data))){
 int side=Math.Min(512,(int)size);
 using(var canvas=new Bitmap(side,side,PixelFormat.Format32bppPArgb)){
 using(var g=Graphics.FromImage(canvas)){
 g.Clear(Color.Transparent);
 g.InterpolationMode=System.Drawing.Drawing2D.InterpolationMode.HighQualityBicubic;
 g.DrawImage(img,0,0,side,side);
 }
 bitmap=canvas.GetHbitmap(Color.FromArgb(0,0,0,0));
 // WTSAT_ARGB: Explorer must preserve the premultiplied alpha channel.
 const uint WTSAT_ARGB=2;
 alpha=WTSAT_ARGB;
 }
 }
 }
}


