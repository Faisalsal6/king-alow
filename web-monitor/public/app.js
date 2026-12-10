const pages = ["beranda","komunitas","akun","layanan","admin"];
function showPage(name){
  if(!pages.includes(name)) name="beranda";
  document.querySelectorAll(".page").forEach(el=>el.classList.toggle("active",el.id===`page-${name}`));
  document.querySelectorAll(".nav-item").forEach(el=>el.classList.toggle("active",el.dataset.target===name));
  history.replaceState(null,"",`#${name}`);
  window.scrollTo({top:0,behavior:"smooth"});
}
document.querySelectorAll("[data-target]").forEach(el=>el.addEventListener("click",()=>showPage(el.dataset.target)));
showPage(location.hash.slice(1)||"beranda");

const statusEl=document.getElementById("serverStatus");
const playersEl=document.getElementById("players");
const maxEl=document.getElementById("maxPlayers");
const meterEl=document.getElementById("playerMeter");
const modeEl=document.getElementById("serverMode");
const portEl=document.getElementById("serverPort");
const messageEl=document.getElementById("serverMessage");
let loading=false;
async function refreshServer(){
  if(loading)return;
  loading=true;
  messageEl.textContent="Memperbarui data server...";
  try{
    const response=await fetch("/api/server",{cache:"no-store",headers:{Accept:"application/json"}});
    if(!response.ok)throw new Error("Respons server tidak tersedia.");
    const data=await response.json();
    if(data.online){
      const players=Number(data.players)||0,max=Number(data.maxPlayers)||0;
      statusEl.className="status-pill online";statusEl.innerHTML="<i></i>ONLINE";
      playersEl.textContent=players;maxEl.textContent=max||"—";
      meterEl.style.width=max?Math.min(100,players/max*100)+"%":"0%";
      modeEl.textContent="Mode: "+(data.gamemode||"Roleplay");
      portEl.textContent="Port: "+(data.port||"—");
      messageEl.textContent="Terakhir diperbarui: "+new Date(data.checkedAt||Date.now()).toLocaleTimeString("id-ID");
    }else{
      statusEl.className="status-pill offline";statusEl.innerHTML="<i></i>OFFLINE";
      playersEl.textContent="0";maxEl.textContent=data.maxPlayers||"—";meterEl.style.width="0%";
      modeEl.textContent="Mode: tidak tersedia";portEl.textContent="Port: "+(data.port||"—");
      messageEl.textContent=data.error||"Server belum dapat dijangkau.";
    }
  }catch(error){
    statusEl.className="status-pill offline";statusEl.innerHTML="<i></i>TIDAK TERHUBUNG";
    messageEl.textContent=error.message||"Gagal mengambil status server.";
  }finally{loading=false;}
}
document.getElementById("refreshServer").addEventListener("click",refreshServer);
refreshServer();
setInterval(refreshServer,30000);

let installPrompt=null;
const installBtn=document.getElementById("installBtn");
window.addEventListener("beforeinstallprompt",event=>{
  event.preventDefault();installPrompt=event;installBtn.hidden=false;
});
installBtn.addEventListener("click",async()=>{
  if(!installPrompt)return;
  installPrompt.prompt();await installPrompt.userChoice;installPrompt=null;installBtn.hidden=true;
});
if("serviceWorker" in navigator){
  window.addEventListener("load",()=>navigator.serviceWorker.register("/sw.js").catch(()=>{}));
}