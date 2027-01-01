using System;
using System.IO;
using System.Net;
using System.Net.Sockets;

// Two peers, one fixed-size message per tick. No sockets exist until the player
// chooses Host or Join. Only a selected LAN/VPN interface is used.
internal sealed class Relay68 : IDisposable {
    public const int Port=30317, Size=288;
    const int Version=0x03170044;
    readonly byte[] rx=new byte[Size],tx=new byte[Size];
    readonly BinaryReader reader;
    readonly BinaryWriter writer;
    Socket listener,peer;
    int filled,sent=Size;
    bool connecting,hello;
    readonly int code;
    public readonly bool Host;
    public bool Ready { get; private set; }
    public int Other { get; private set; }
    public static bool Private(IPAddress ip){
        if(ip==null||ip.AddressFamily!=AddressFamily.InterNetwork)return false;
        var a=ip.GetAddressBytes();
        return a[0]==10||a[0]==127||a[0]==192&&a[1]==168||
            a[0]==172&&a[1]>=16&&a[1]<=31||a[0]==100&&a[1]>=64&&a[1]<=127||
            a[0]==26; // Radmin VPN uses 26.x; only accept explicitly selected local addresses as host.
    }
    public Relay68(bool host,IPAddress address,int pin,int port=Port){
        if(!Private(address)||pin<100000||pin>999999)throw new ArgumentException();
        Host=host;code=pin;
        reader=new BinaryReader(new MemoryStream(rx,false));
        writer=new BinaryWriter(new MemoryStream(tx,true));
        try{
            var endpoint=new IPEndPoint(address,port);
            if(host){
                listener=NewSocket();listener.ExclusiveAddressUse=true;
                listener.Bind(endpoint);listener.Listen(1);
            }else{
                peer=NewSocket();connecting=true;
                try{peer.Connect(endpoint);}
                catch(SocketException e)when(Wait(e)){}
            }
        }catch{Dispose();throw;}
    }
    static Socket NewSocket(){
        return new Socket(AddressFamily.InterNetwork,SocketType.Stream,ProtocolType.Tcp){Blocking=false,NoDelay=true};
    }
    static bool Wait(SocketException e){
        return e.SocketErrorCode==SocketError.WouldBlock||e.SocketErrorCode==SocketError.InProgress||
            e.SocketErrorCode==SocketError.AlreadyInProgress;
    }
    void Flush(){
        if(sent==Size)return;
        try{
            int n=peer.Send(tx,sent,Size-sent,SocketFlags.None);
            if(n<=0)throw new EndOfStreamException();
            sent+=n;
        }catch(SocketException e)when(Wait(e)){}
    }
    public bool Send(Action<BinaryWriter> payload){
        if(!Ready||sent!=Size)return false;
        Array.Clear(tx,0,Size);writer.BaseStream.Position=0;writer.Write(Version);payload(writer);
        sent=0;Flush();return true;
    }
    void Hello(int hero){
        writer.BaseStream.Position=0;writer.Write(Version);writer.Write(code);writer.Write(hero);
        writer.Write(Host);sent=0;hello=true;Flush();
    }
    // Returns the number of complete packets consumed. Partial reads persist.
    public int Pump(int hero,Action<int> start,Action<BinaryReader> receive){
        if(peer==null){
            if(!listener.Poll(0,SelectMode.SelectRead))return 0;
            peer=listener.Accept();peer.Blocking=false;peer.NoDelay=true;
            listener.Close();listener=null;
        }
        if(connecting){
            if(peer.Poll(0,SelectMode.SelectError))throw new IOException();
            if(!peer.Poll(0,SelectMode.SelectWrite))return 0;
            connecting=false;
        }
        Flush();
        if(!Host&&!hello)Hello(hero);
        int count=0;
        while(count<8&&peer.Poll(0,SelectMode.SelectRead)){
            int n;
            try{n=peer.Receive(rx,filled,Size-filled,SocketFlags.None);}
            catch(SocketException e)when(Wait(e)){break;}
            if(n<=0)throw new EndOfStreamException();
            filled+=n;if(filled<Size)continue;
            count++;filled=0;reader.BaseStream.Position=0;
            if(reader.ReadInt32()!=Version)throw new InvalidDataException();
            if(!Ready){
                if(reader.ReadInt32()!=code)throw new InvalidDataException();
                Other=reader.ReadInt32();
                if(Other<0||Other>2||reader.ReadBoolean()==Host)throw new InvalidDataException();
                if(Host)Hello(hero);
                Ready=true;start(Other);
            }else receive(reader);
        }
        return count;
    }
    public void Dispose(){
        peer?.Close();listener?.Close();writer.Dispose();reader.Dispose();
    }
}
