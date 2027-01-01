using System;
using System.IO;
using System.Net;
using System.Net.NetworkInformation;
using System.Net.Sockets;
using System.Collections.Generic;
using UnityEngine;
using static UnityEngine.Mathf;

public partial class Night52 {
    Relay68 link68;
    bool lobby68,background68;
    string address68="",pin68="",message68="";
    readonly List<IPAddress> interfaces68=new List<IPAddress>();
    int adapter68;
    float waiting68,send68,quit68;
    bool Duo68=>link68!=null&&link68.Ready;
    bool Visitor68=>Duo68&&!link68.Host;

    void OpenRoom68(){
        lobby68=true;pin68=message68="";interfaces68.Clear();adapter68=0;
        try{
            foreach(var nic in NetworkInterface.GetAllNetworkInterfaces()){
                if(nic.OperationalStatus!=OperationalStatus.Up)continue;
                foreach(var u in nic.GetIPProperties().UnicastAddresses)
                    if(Relay68.Private(u.Address)&&!IPAddress.IsLoopback(u.Address)&&!interfaces68.Contains(u.Address))
                        interfaces68.Add(u.Address);
            }
        }catch(Exception e)when(e is NetworkInformationException||e is NotImplementedException||e is NotSupportedException){}
        interfaces68.Add(IPAddress.Loopback);
    }
    void Connect68(bool host){
        if(link68!=null)return;
        IPAddress ip=interfaces68[adapter68];int code;
        if(host){
            using(var random=System.Security.Cryptography.RandomNumberGenerator.Create()){
                var b=new byte[4];random.GetBytes(b);code=100000+(int)(BitConverter.ToUInt32(b,0)%900000);
            }
            pin68=code.ToString();
        }else if(!IPAddress.TryParse(address68.Trim(),out ip)||!Relay68.Private(ip)||
            (ip.GetAddressBytes()[0]==26&&!interfaces68.Exists(a=>a.GetAddressBytes()[0]==26))||
            pin68.Length!=6||!int.TryParse(pin68,out code)||code<100000){
            message68="Проверь локальный IPv4 и шесть цифр кода.";return;
        }
        try{
            link68=new Relay68(host,ip,code);waiting68=Real;send68=quit68=0;
            background68=Application.runInBackground;Application.runInBackground=true;
            message68=host?"Ждём напарника. Передай ему адрес и код.":"Соединяемся…";
        }catch(Exception e)when(e is SocketException||e is NotSupportedException){
            message68="Сеть недоступна или порт 30317 уже занят.";
        }
    }
    void CloseRoom68(string reason=""){
        bool started=Duo68;
        if(link68!=null){link68.Dispose();link68=null;Application.runInBackground=background68;}
        if(partner68)Destroy(partner68);
        if(sentry68)Destroy(sentry68);
        if(mateSkin68!=null){Destroy(mateSkin68.row);mateSkin68=null;}
        if(started)Main();
        lobby68=reason.Length>0;message68=reason;pin68="";
    }
    bool PollRoom68(){
        if(page==Page.Select&&!lobby68&&Key(KeyCode.F6)){OpenRoom68();return true;}
        if(lobby68&&Key(KeyCode.Escape)){CloseRoom68();return true;}
        if(link68==null)return lobby68;
        try{
            if(link68.Pump(hero,BeginDuo68,Read68)>0)waiting68=Real;
            if(Real-waiting68>(Duo68?10:link68.Host?120:12)){
                CloseRoom68("Время ожидания истекло. Создай комнату заново.");return true;
            }
            if(!Duo68)return true;
            if(Real>=send68&&link68.Send(Write68)){send68=Real+.033f;outHit68=outHurt68=0;}
        }catch(Exception e)when(e is SocketException||e is IOException||e is InvalidDataException){
            CloseRoom68(e is InvalidDataException?"Код или версия игры не совпадают.":"Связь прервалась. Проверь адрес и локальную сеть.");return true;
        }
        if(Key(KeyCode.Escape)){
            if(Real<quit68||result68!=0){CloseRoom68();return true;}
            quit68=Real+2.5f;
        }
        float h=Min(.05f,Time.unscaledDeltaTime);
        if(result68!=0){Result68();return true;}
        Partner68(h);
        if(Visitor68)Mirror68(h);
        if(hp<=0&&down68<=0)Down68();
        if(down68<=0)return false;
        down68=Max(0,down68-h);
        if(down68==0){
            Warp(new Vector3(link68.Host?78:82,0,-8));hp=baseHealth*.6f;safe=2.3f;
            avatar.SetActive(true);if(weapon)weapon.SetActive(true);Sound("seal");
        }else{
            clock+=h;safe=0;CameraTick();
            cam.transform.rotation=Quaternion.LookRotation(driver68.pos+Vector3.up*1.35f-cam.transform.position);
            if(!Visitor68)Combat(h);
            Tick64(h);
        }
        return true;
    }
    void RoomCard68(){
        RectInk(0,0,1280,720,new Color(.012f,.026f,.044f,.82f));
        CutPanel(278,94,724,528,Ink,22);
        RectInk(278,124,5,71,Jade);
        Heading("03:17   /   ПАРНЫЙ РЕЙС",318,122,29,White,614);
        TextAt("ДЕПО     •     "+Names[hero]+"     /     Два игрока в одной сети или VPN",320,173,17,Jade,643);
        TextAt("Выбор героини — в главном меню. Нужна одинаковая версия игры.",320,208,16,Muted,645);
        bool idle=link68==null;
        RectInk(319,253,640,1,Tile);
        Heading("СОЗДАТЬ",320,271,17,Gold);
        string ip=interfaces68[adapter68].ToString();
        if(idle){
            if(Button(ip+"    ›",320,305,247,false,42))adapter68=(adapter68+1)%interfaces68.Count;
            if(Button("Открыть комнату",690,305,265,true,42)){Connect68(true);return;}
        }else{
            TextAt(link68.Host?ip+"     /     Код    "+pin68:"Ожидание ответа…",320,306,22,White,600);
        }
        TextAt("Нажми на адрес для смены адаптера. 127.0.0.1 работает только на этом ПК.",320,356,15,Muted,646);
        RectInk(319,399,640,1,Tile);
        Heading("ВОЙТИ     /     IPv4 владельца и код",320,412,17,Gold);
        if(idle){
            var field=new GUIStyle(GUI.skin.textField){font=type.font,fontSize=19,alignment=TextAnchor.MiddleLeft};
            address68=GUI.TextField(new Rect(320,450,224,43),address68,15,field);
            pin68=GUI.TextField(new Rect(562,450,109,43),pin68,6,field);
            if(Button("Подключиться",690,450,265,false,43)){Connect68(false);return;}
        }
        TextAt(message68,320,506,17,Cream,650);
        if(Button("Esc    Назад",320,555,179,false,39))CloseRoom68();
        TextAt("ЛОКАЛЬНАЯ СЕТЬ    /    TCP 30317",635,559,15,Muted,326);
    }
    void DuoHud68(){
        Panel(949,27,296,63,true);
        TextAt(Names[link68.Other]+"    /    "+(mateHp68<=0?"Вне боя":CeilToInt(mateHp68)+" ОЗ"),966,35,17,Jade,260);
        RectInk(966,69,255,4,Tile);RectInk(966,69,255*Clamp01(mateHp68/100),4,Jade);
        if(down68>0||Real<quit68){
            Panel(393,420,494,55,true);
            TextAt(Real<quit68?"Ещё раз Esc — покинуть рейс":"Возвращение через "+CeilToInt(down68)+" с    /    Держись, напарник",416,432,18,Gold,451);
        }
        if(result68!=0){
            CutPanel(370,258,540,160,Ink,18);
            Heading(result68==1?"МАШИНИСТ ПОВЕРЖЕН":"РЕЙС ПРЕРВАН",403,287,25,result68==1?Jade:Red,485);
            TextAt(result68==1?"Вы оба выбрались из депо.":"Оба бойца выбыли.",405,333,17,Cream);
            TextAt("Esc    Вернуться в меню",405,373,16,Muted);
        }
    }
}
