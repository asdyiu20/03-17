using System;
using System.IO;
using System.Net;
using System.Net.Sockets;
using System.Threading;

static class RelayChecks {
    static int Port(){
        var s=new TcpListener(IPAddress.Loopback,0);s.Start();
        int n=((IPEndPoint)s.LocalEndpoint).Port;s.Stop();return n;
    }
    static void Check(bool ok){if(!ok)throw new Exception("Test failed");}
    static void Bad(BinaryReader r){throw new Exception("unexpected packet");}
    static void Main(){
        Check(!Relay68.Private(IPAddress.Any)&&!Relay68.Private(IPAddress.Broadcast));
        Check(Relay68.Private(IPAddress.Loopback)&&Relay68.Private(IPAddress.Parse("192.168.10.2")));
        int port=Port();
        using(var a=new Relay68(true,IPAddress.Loopback,123456,port))
        using(var b=new Relay68(false,IPAddress.Loopback,123456,port)){
            int na=0,nb=0,sa=0,sb=0;
            for(int i=0;i<5000&&(na<200||nb<200);i++){
                a.Pump(0,id=>Check(id==2),r=>{Check(r.ReadInt32()==na++);Check(r.ReadString()=="Акаме");});
                b.Pump(2,id=>Check(id==0),r=>{Check(r.ReadInt32()==nb++);Check(r.ReadString()=="Курису");});
                if(sa<200&&a.Send(w=>{w.Write(sa);w.Write("Курису");}))sa++;
                if(sb<200&&b.Send(w=>{w.Write(sb);w.Write("Акаме");}))sb++;
                Thread.Sleep(1);
            }
            Check(na==200&&nb==200&&a.Ready&&b.Ready);
            Console.WriteLine("OK paired peers / 400 ordered messages");
        }
        port=Port();
        using(var a=new Relay68(true,IPAddress.Loopback,123456,port))
        using(var b=new Relay68(false,IPAddress.Loopback,999999,port)){
            bool rejected=false;
            for(int i=0;i<500&&!rejected;i++){
                b.Pump(2,id=>Check(false),Bad);
                try{a.Pump(0,id=>Check(false),Bad);}catch(InvalidDataException){rejected=true;}
                Thread.Sleep(1);
            }
            Check(rejected&&!a.Ready&&!b.Ready);Console.WriteLine("OK rejected incorrect code");
        }
        port=Port();
        using(var host=new Relay68(true,IPAddress.Loopback,654321,port))
        using(var guest=new TcpClient()){
            guest.Connect(IPAddress.Loopback,port);
            var raw=guest.GetStream();var bytes=new byte[Relay68.Size];
            var w=new BinaryWriter(new MemoryStream(bytes));
            w.Write(0x03170044);w.Write(654321);w.Write(1);w.Write(false);
            raw.Write(bytes,0,21);Thread.Sleep(10);
            Check(host.Pump(2,id=>Check(false),Bad)==0&&!host.Ready);
            raw.Write(bytes,21,bytes.Length-21);
            for(int i=0;i<500&&!host.Ready;i++){host.Pump(2,id=>Check(id==1),Bad);Thread.Sleep(1);}
            Check(host.Ready);Console.WriteLine("OK fragmented handshake");
            guest.Close();bool left=false;
            for(int i=0;i<500&&!left;i++){
                try{host.Pump(2,id=>Check(false),Bad);}catch(IOException){left=true;}catch(SocketException){left=true;}
                Thread.Sleep(1);
            }
            Check(left);Console.WriteLine("OK disconnect");
        }
    }
}
