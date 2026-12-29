"use strict";

const $ = id => document.getElementById(id);
const h = value => String(value ?? "").replace(/[&<>"']/g, c => ({
  "&":"&amp;", "<":"&lt;", ">":"&gt;", '"':"&quot;", "'":"&#39;"
}[c]));
const money = value => Number(value ?? 0).toLocaleString("tr-TR", {style:"currency", currency:"TRY"});
const fmt = value => value ? String(value).slice(0,10).split("-").reverse().join(".") : "—";
const time = value => value ? fmt(value) + " " + String(value).slice(11,19) : "—";
const today = (offset = 0) => {
  const d = new Date();
  d.setDate(d.getDate() + offset);
  return [d.getFullYear(), d.getMonth()+1, d.getDate()].map(x => String(x).padStart(2,"0")).join("-");
};
const roleTitles = {ADMIN:"Yönetici", RESEPSIYONIST:"Resepsiyonist", MISAFIR:"Misafir"};
const statuses = {
  musait:["Müsait","good"], dolu:["Dolu","blue"], bakimda:["Bakımda","red"], temizlikte:["Temizlikte","amber"],
  onayli:["Onaylı","good"], beklemede:["Beklemede","amber"], iptal:["İptal","red"], tamamlandi:["Tamamlandı","good"],
  bekliyor:["Bekliyor","amber"], devam_ediyor:["Devam ediyor","blue"], "Giriş":["Giriş","good"], "Çıkış":["Çıkış","amber"]
};
function badge(key) {
  const [title,color] = Object.hasOwn(statuses,key) ? statuses[key] : [key ?? "—",""];
  return `<span class="badge ${color}">${h(title)}</span>`;
}
const button = (name,action,id="",cls="soft mini",disabled=false) =>
  `<button type="button" class="${cls}" data-action="${action}" data-id="${h(id)}" ${disabled?"disabled":""}>${h(name)}</button>`;
const field = (label,name,type="text",value="",extra="required") =>
  `<label>${h(label)}<input name="${name}" type="${type}" value="${h(value)}" ${extra}></label>`;
const numeric = (label,name,value=1) => field(label,name,"number",value,'min="1" step="1" required');
const dateFields = values => field("Giriş tarihi","giris_tarihi","date",values?.giris_tarihi || today()) +
  field("Çıkış tarihi","cikis_tarihi","date",values?.cikis_tarihi || today(1));
function select(label,name,choices,value,required=true) {
  return `<label>${h(label)}<select name="${name}" ${required?"required":""}>` +
    choices.map(([v,text]) => `<option value="${h(v)}" ${String(value)===String(v)?"selected":""}>${h(text)}</option>`).join("") +
    "</select></label>";
}
const panel = (title,body,aside="") =>
  `<section class="panel"><div class="row"><h2>${h(title)}</h2>${aside}</div>${body}</section>`;
const glyph = {
  user:'M16 8a4 4 0 1 1-8 0 4 4 0 0 1 8 0ZM4 21v-1c0-4 3-5 8-5s8 1 8 5v1',
  lock:'M5 10h14v11H5zM8 10V7a4 4 0 0 1 8 0v3m-4 5v2',
  eye:'M2 12c4-9 16-9 20 0-4 9-16 9-20 0Zm13 0a3 3 0 1 0-6 0 3 3 0 1 0 6 0Z',
  eyeOff:'M3 3l18 18M6 6Q3 9 2 12C5 19 13 21 18 18M10 5c5-1 10 2 12 7l-2 3m-11-5a3 3 0 0 0 4 5',
  key:'M21 8a6 6 0 1 1-12 0 6 6 0 1 1 12 0Zm-2-2h-1M10 12l-8 8h4l1-1v-2h2l3-3',
  bell:'M2 18h20m-18-3a8 8 0 0 1 16 0H4Zm8-8V4m-2 0h4',
  bag:'M3 8h18v12H3zM9 8V5q0-1 1-1h4q1 0 1 1v3m-8 0v12m10-12v12',
  arrow:'M4 12h16m-6-6 6 6-6 6',
  logout:'M13 4H5Q3 4 3 6v12q0 2 2 2h8M9 12h12m-5-5 5 5-5 5',
  calendar:'M4 5h16v16H4zM8 3v4m8-4v4M4 10h16M8 14h2m4 0h2M8 17h2',
  refresh:'M21 4v6h-6M3 20v-6h6M20 10a8 8 0 0 0-14-4M4 14a8 8 0 0 0 14 4',
  bed:'M3 19v-9a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2v9M3 14h18M3 17h18M12 8v6M6 11h3m6 0h3',
  service:'M4 6h12v7a5 5 0 0 1-5 5H9a5 5 0 0 1-5-5V6Zm12 2h2a3 3 0 0 1 0 6h-2M2 21h18M8 2v1m4-1v1',
  receipt:'M5 3l2 1.5L9.5 3 12 4.5 14.5 3 17 4.5 19 3v18l-2-1.5-2.5 1.5-2.5-1.5L9.5 21 7 19.5 5 21ZM9 9h6m-6 4h4',
  wallet:'M19 8H5c-3 0-3-5 0-5h12v5M3 6v13q0 2 2 2h14q2 0 2-2V10q0-2-2-2m2 4h-6v5h6m-3-2.5h.1',
  undo:'M3 4v6h6m-6 0a9 9 0 1 1 2 8m7-10v5l3 2',
  ok:'M20 6 9 17l-5-5',
  activity:'M3 12h5l3-8 4 16 3-8h3',
  door:'M2 21h20M5 21V4h14v17M14 13h1',
  warn:'M12 3 2 21h20L12 3Zm0 7v4m0 3v.2',
  clean:'M11 3c0 6-3 9-9 9 6 0 9 3 9 9 0-6 3-9 9-9-6 0-9-3-9-9Zm8-1v5m-2.5-2.5h5',
  enter:'M3 12h12M10 7l5 5-5 5M13 3h7v18h-7',
  chart:'M4 3v17h17M8 16v-5m5 5V6m5 10V9',
  person:'M12 7a3 3 0 1 1-6 0 3 3 0 0 1 6 0ZM3 19v-1a6 5 0 0 1 12 0v1M16 4a3 3 0 0 1 0 6m2 4a5 5 0 0 1 3 5'
};
function icon(key) {
  return `<svg class="icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="${glyph[key]}"/></svg>`;
}
document.querySelectorAll("[data-icon]").forEach(el=>el.outerHTML=icon(el.dataset.icon));
function showPassword(visible) {
  $("password").type=visible ? "text" : "password";
  $("eye").innerHTML=icon(visible?"eyeOff":"eye");
  $("eye").setAttribute("aria-pressed",String(visible));
  $("eye").setAttribute("aria-label",visible ? "Parolayı gizle" : "Parolayı göster");
}
$("eye").addEventListener("click",()=>showPassword($("password").type==="password"));
function markDemo(id) {
  document.querySelectorAll(".accounts button").forEach(b=>b.setAttribute("aria-pressed",String(b.dataset.id===id)));
}
$("loginForm").addEventListener("input",()=>markDemo(""));
const roomImage = id=>`assets/oda-${[1,2,3,4].includes(Number(id))?Number(id):2}.svg`;
const readableDate=value=>new Date(String(value).slice(0,10)+"T12:00:00").toLocaleDateString("tr-TR",{day:"numeric",month:"short"});
const metric=(label,value,accent=false,key="chart")=>`
  <div class="metric ${accent?"accent":""}">
    <span class="metric-icon ${key}">${icon(key)}</span><div><small>${h(label)}</small><b>${h(value)}</b></div>
  </div>`;
function logDetail(value) {
  if (!value) return "—";
  let info;
  try { info=typeof value==="string"?JSON.parse(value):value; } catch {return h(value)}
  if(!info || typeof info!=="object") return h(value);
  const note=info.konaklama_id!=null ? `Konaklama #${info.konaklama_id} · ${money(info.tutar)}` :
    `Oda ID ${info.oda_id} · ${statuses[info.durum]?.[0]||info.durum}`;
  return `<details><summary>${h(note)}</summary><code>${h(JSON.stringify(info,null,2))}</code></details>`;
}

function table(head,rows,empty="Gösterilecek kayıt yok.") {
  if (!rows.length) return `<p class="empty">${h(empty)}</p>`;
  return `<div class="scroll"><table><thead><tr>${head.map(x=>`<th>${h(x)}</th>`).join("")}</tr></thead><tbody>` +
    rows.map(row => "<tr>" + row.map(v => `<td>${v}</td>`).join("") + "</tr>").join("") + "</tbody></table></div>";
}
function render(html) { $("content").innerHTML = html; }

let session, page, busy = false;
let selection, account, comparison, payments = "kredi_karti";
let filter, guestRooms = [], reservations = [], resource, records = [], month;
const staff = "/resepsiyon";
const reservationPath = () => (session.role==="MISAFIR" ? "/misafir" : staff) + "/rezervasyonlar";
const guest = () => session.role === "MISAFIR";

function notify(message, status, kind="") {
  const target = session ? $("result") : $("loginResult");
  target.innerHTML = message ? `<div class="notice ${kind}">${icon(kind?"warn":"ok")}<span>${status?`<strong>HTTP ${h(status)}</strong> `:""}${h(message)}</span></div>` : "";
}

async function api(path,method="GET",body) {
  const headers = {};
  if (session) headers.Authorization = "Bearer " + session.token;
  if (body) headers["Content-Type"] = "application/json";
  let res;
  try {
    res = await fetch("/api"+path,{method,headers,body:JSON.stringify(body),signal:AbortSignal.timeout(18000)});
  } catch {
    throw new Error("Sunucuya ulaşılamadı. Spring Boot bağlantısını kontrol edip sayfayı yenileyin.");
  }
  const data = await res.json().catch(()=>null);
  if (!res.ok) {
    const defaults = {400:"Formdaki bilgileri kontrol edin.",401:"Kullanıcı adı veya parola hatalı.",403:"Bu işlem için yetkiniz yok.",409:"İşlem mevcut kayıtlarla çakışıyor."};
    const err = new Error(data?.hata || data?.mesaj || defaults[res.status] || "İstek tamamlanamadı.");
    err.status = res.status;
    if (res.status===401 && session) {
      logout();
      err.message = "Oturumunuz sona erdi. Tekrar giriş yapın.";
    }
    throw err;
  }
  if (method!=="GET") notify(data?.mesaj || "İşlem başarıyla tamamlandı.",res.status);
  return data;
}
async function run(task) {
  if (busy) return;
  busy=true;
  document.body.classList.add("busy");
  document.body.setAttribute("aria-busy","true");
  notify("");
  try {
    await task();
  } catch (e) {
    notify(e.message,e.status,"error");
  } finally {
    busy=false;
    document.body.classList.remove("busy");
    document.body.removeAttribute("aria-busy");
    if ($("result").textContent || $("loginResult").textContent) window.scrollTo(0,0);
  }
}

const sections = {
  today:["Günün akışı","M4 5h16v15H4zM8 3v4m8-4v4M4 10h16M8 14h3m2 0h3"],
  reservations:["Rezervasyonlar","M5 4h14v16H5zM9 3h6v4H9zM9 12h6m-6 4h6"],
  stays:["Konaklamalar","M3 18v-8a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2v8M3 13h18M3 16h18M12 8v5"],
  checkout:["Çıkış ve ödeme","M4 5h16v14H4zM4 10h16M8 15h3"],
  rooms:["Oda durumu","M5 21V3h14v18M3 21h18M15 12h1"],
  manage:["Otel yönetimi","M3 21h18M5 21V4h14v17M9 8h1m4 0h1M9 12h1m4 0h1M10 21v-5h4v5"],
  report:["Aylık rapor","M4 3v17h17M8 16v-5m5 5V6m5 10V9"],
  search:["Oda ara","M16 16l5 5M18 10a8 8 0 1 1-16 0 8 8 0 0 1 16 0"],
  history:["Rezervasyonlarım","M3 12a9 9 0 1 0 3-7L3 8m0-5v5h5m4-1v5l4 2"]
};
function loginTab(register) {
  showPassword(false);
  $("loginForm").hidden = register;
  $("registerForm").hidden = !register;
  document.querySelector('[data-action="login-tab"]').setAttribute("aria-pressed",String(!register));
  document.querySelector('[data-action="register-tab"]').setAttribute("aria-pressed",String(register));
}
function logout() {
  session = page = account = comparison = selection = filter = undefined;
  guestRooms=[]; reservations=[]; records=[]; render("");
  $("result").textContent="";
  $("shell").hidden=true; $("welcome").hidden=false;
  markDemo("admin"); $("loginForm").reset(); $("registerForm").reset(); loginTab(false);
}
async function openPanel(data) {
  if (!data?.token || !Object.hasOwn(roleTitles,data.role)) throw new Error("Giriş yanıtı geçersiz.");
  session=data;
  $("loginResult").textContent="";
  $("welcome").hidden=true; $("shell").hidden=false;
  $("role").textContent=roleTitles[data.role];
  $("user").textContent=data.username;
  $("avatar").textContent=data.username.slice(0,1).toLocaleUpperCase("tr-TR");
  $("day").textContent=new Date().toLocaleDateString("tr-TR",{dateStyle:"full"});
  resource="odalar"; month=today().slice(0,7); payments="kredi_karti";
  const allowed = guest()?["search","history"]:["today","reservations","stays","checkout","rooms"];
  if (data.role==="ADMIN") allowed.push("manage","report");
  $("menu").innerHTML=allowed.map(key => `<button data-action="page" data-id="${key}">
    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="${sections[key][1]}"/></svg>
    ${sections[key][0]}</button>`).join("");
  await show(guest()?"search":"checkout");
}
async function show(key) {
  if (page !== key) render("");
  page=key;
  $("content").dataset.page=key;
  $("title").textContent=sections[key][0];
  for(const item of $("menu").children) item.setAttribute("aria-current",item.dataset.id===key?"page":"false");
  $("menu").querySelector('[aria-current="page"]').scrollIntoView({block:"nearest",inline:"center"});
  window.scrollTo(0,0);
  await ({today:daily,reservations:bookings,stays,checkout,rooms,manage,report,search,history:bookings})[key]();
}

$("registerForm").innerHTML = `<h2>Misafir hesabı açın</h2><div class="fields pair">` +
  field("Ad","ad") + field("Soyad","soyad") + field("TC veya pasaport no.","tc_pasaport_no","text","",'maxlength="20" required') +
  field("Telefon","telefon","tel") + "</div>" + field("E-posta","eposta","email") + field("Kullanıcı adı","username") +
  field("Parola (en az 8 karakter)","password","password","",'autocomplete="new-password" minlength="8" required') +
  '<button class="primary" type="submit">Hesap aç <span>→</span></button>';


function activeOptions(stays) {
  return stays.map(s=>[s.konaklama_id,`#${s.konaklama_id} · Oda ${s.oda_numarasi} · ${s.misafir_adi}`]);
}
const evidence = [
  ["rezervasyon_durumu","Rezervasyon",badge],["oda_durumu","Oda",badge],
  ["gercek_cikis_zamani","Gerçek çıkış",time],["odeme_sayisi","Ödeme kaydı",String],
  ["odenen_tutar","Ödenen",money],["kalan_tutar","Kalan",money],["log_sayisi","İşlem günlüğü",String]
];
function evidenceTable(current) {
  const before = comparison?.before || current;
  const after = comparison?.after;
  const rows=evidence.map(([key,label,format]) => {
    const changed=after && String(before[key])!==String(after[key]);
    const value=v=>format===badge ? badge(v) : h(format(v));
    return `<tr><td>${h(label)}</td><td>${value(before[key])}</td><td class="${changed?"changed":""}">${after?value(after[key]):"—"}</td></tr>`;
  });
  return `<div class="scroll"><table><thead><tr><th>Alan</th><th>Önce</th><th>Sonra</th></tr></thead><tbody>${rows.join("")}</tbody></table></div>`;
}
async function checkout() {
  const active=await api(staff+"/aktif");
  const options=activeOptions(active).sort((a,b)=>a[0]-b[0]);
  selection ||= options[0]?.[0];
  if(!selection) {
    render(panel("Açık hesap bulunamadı","<p>Önce bir rezervasyon için giriş yapın.</p>",button("Rezervasyonlar","page","reservations")));
    return;
  }
  const [current,logs]=await Promise.all([api(staff+"/hesap/"+selection),api(staff+"/loglar")]);
  account=current;
  const closed=Boolean(current.gercek_cikis_zamani);
  const stay=active.find(row=>Number(row.konaklama_id)===Number(selection));
  if (!stay) options.unshift([selection,`#${selection} · Oda ${current.oda_numarasi} · Kapandı`]);
  const amount=Number(current.kalan_tutar);
  const range=stay?`${readableDate(stay.giris_tarihi)} – ${readableDate(stay.cikis_tarihi)}`:time(current.gercek_cikis_zamani);
  const choice=`<section class="stay-strip">
    <div class="room-label">${icon("key")}<b>${h(current.oda_numarasi)}</b></div>
    <div class="choose-stay">${select("Konaklama","konaklama",options,selection)}</div>
    <div class="stay-info"><small>${stay?"Planlanan tarihler":"Çıkış zamanı"}</small><strong>${icon("calendar")}${h(range)}</strong></div>
    <div class="stay-info"><small>Oda durumu</small>${badge(current.oda_durumu)}</div>
  </section>`;
  const totals=`<div class="metrics amounts">
    ${metric(`Oda · ${current.gece_sayisi} gece`,money(current.oda_toplam),false,"bed")}
    ${metric("Ek hizmet",money(current.ek_hizmet_toplam),false,"service")}
    ${metric("Hesap toplamı",money(current.genel_toplam),false,"receipt")}
    ${metric("Kalan tutar",money(amount),true,"wallet")}</div>`;
  const method=select("Ödeme yöntemi","odeme_turu",[["kredi_karti","Kredi kartı"],["nakit","Nakit"],["havale","Havale"]],payments);
  const commands=panel("Ödeme işlemi",closed ?
    `<div class="paid">${icon("ok")}<h3>Çıkış tamamlandı</h3><p>Ödeme kaydedildi. Oda temizliğe alındı.</p>
    ${button("Aktif konaklamalar","page","stays")}</div>`:
    `${method}
    <div class="actions">
      <button type="button" class="warn" data-action="rollback" data-id="${h(selection)}" ${amount<=1?"disabled":""}>
        ${icon("undo")}<span>Eksik ödeme dene</span><strong>${h(money(Math.max(0,amount-1)))}</strong>
      </button>
      <button type="button" data-action="pay" data-id="${h(selection)}" ${amount<=0?"disabled":""}>
        ${icon("ok")}<span>Ödemeyi al ve çıkışı yap</span><strong>${h(money(amount))}</strong>
      </button>
    </div>
    <p class="hint">Hesap bugünkü çıkışa göre, en az bir gecelik hesaplanır. Eksik ödeme denemesi 1 TL eksik gönderir.</p>
    <small class="source">MySQL · sp_checkout_islemi</small>`);
  const label=comparison?.label;
  const evidencePanel=panel("İşlem öncesi ve sonrası",evidenceTable(current),
    `<span class="badge ${label==="COMMIT"?"good":label==="ROLLBACK"?"amber":""}">${h(label||"İşlem bekleniyor")}</span>`);
  const journal=panel("İşlem günlüğü",table(["Zaman","Tablo","İşlem","Kayıt","Eski değer","Yeni değer"],
    logs.map(l=>[h(time(l.islem_zamani)),h(l.tablo_adi),badge(l.islem_turu),h(l.kayit_id),logDetail(l.eski_veri),logDetail(l.yeni_veri)])),
    '<span class="hint">Son 20 kayıt · IslemLog</span>');
  render(choice+totals+`<div class="checkout">${commands}${evidencePanel}</div>`+journal);
}

async function charge(wrong) {
  const before = await api(staff+"/hesap/"+selection);
  if (before.gercek_cikis_zamani || Number(before.kalan_tutar)!==Number(account.kalan_tutar)) {
    comparison=undefined; await checkout();
    throw new Error("Hesap değişti. Yeni tutarı kontrol edin.");
  }
  const total = Number(before.kalan_tutar);
  let failure;
  try {
    await api(staff+"/checkout","POST",{
      konaklama_id:Number(selection), odeme_turu:payments, odeme_tutar:Number((total-(wrong?1:0)).toFixed(2))
    });
  } catch (e) {
    if (e.status!==409) throw e;
    failure=e;
  }
  const after=await api(staff+"/hesap/"+selection);
  const intact=evidence.every(([key])=>String(before[key])===String(after[key]));
  const done=after.gercek_cikis_zamani && Number(after.kalan_tutar)===0;
  const label=failure ? (intact?"ROLLBACK":"Kontrol gerekli") : (done?"COMMIT":"Kontrol gerekli");
  comparison={before,after,label};
  await checkout();
  if(failure) {
    notify(`${label} · ${failure.message} ${intact?"Kontrol edilen değerler değişmedi.":"Hesap bilgilerini kontrol edin."}`,failure.status,intact?"rollback":"error");
  } else if (!done || wrong) {
    notify("Beklenmeyen sonuç. Ödeme ve çıkış kayıtlarını inceleyin.",null,"error");
  }
}

async function daily() {
  const list=await api(staff+"/bugun");
  const incoming=list.filter(r=>r.islem==="Giriş").length;
  render(`<div class="metrics">${metric("Bugünkü girişler",incoming,true,"enter")}${metric("Bugünkü çıkışlar",list.length-incoming,false,"logout")}</div>`+
    '<small class="source">VIEW · v_bugun_giris_cikis</small>'+panel("Bugünün giriş ve çıkışları",table(["İşlem","Rez. ID","Misafir","Oda","Giriş","Çıkış","Durum",""],
      list.map(r=>[badge(r.islem),h(r.rezervasyon_id),h(r.misafir_adi),h(r.oda_numarasi),h(fmt(r.giris_tarihi)),h(fmt(r.cikis_tarihi)),badge(r.durum),
        r.islem==="Çıkış" && r.konaklama_id ? button("Hesap","account",r.konaklama_id) : checkinBtn(r)]))));
}
function checkinBtn(r) {
  return !r.konaklama_id && r.durum==="onayli" && r.giris_tarihi<=today() && today()<r.cikis_tarihi
    ? button("Giriş yap","checkin",r.rezervasyon_id) : "";
}
function bookingRows(list) {
  const rows=list.map(r=>{
    const active=["onayli","beklemede"].includes(r.durum);
    return [h(r.rezervasyon_id),...(guest()?[]:[h(r.misafir_id)]),h(r.oda_numarasi??r.oda_id),h(fmt(r.giris_tarihi)),h(fmt(r.cikis_tarihi)),
      h(r.kisi_sayisi),badge(r.durum),...(guest() ? [h(time(r.gercek_giris_zamani)),h(time(r.gercek_cikis_zamani)),
        active && !r.gercek_giris_zamani && r.giris_tarihi>=today() ? button("İptal et","cancel",r.rezervasyon_id,"danger mini"):""] :
        [r.konaklama_id && active ? button("Hesap","account",r.konaklama_id) : checkinBtn(r)])];
  });
  return table(["Rez. ID",...(guest()?[]:["Misafir ID"]),"Oda","Giriş","Çıkış","Kişi","Durum",...(guest()?["Gerçek giriş","Gerçek çıkış"]:[]),"İşlem"],rows);
}
async function bookings(last) {
  reservations=await api(reservationPath());
  const form=guest()?"":panel("Yeni rezervasyon",
    `<form id="booking" class="fields">${numeric("Misafir ID","misafir_id",last?.misafir_id)}${numeric("Oda ID","oda_id",last?.oda_id)}
     ${dateFields(last)}${numeric("Kişi","kisi_sayisi",last?.kisi_sayisi)}<button>Kaydet</button></form>`);
  render(form + panel(guest()?"Rezervasyon geçmişi":"Rezervasyon listesi",`<div id="bookingRows">${bookingRows(reservations)}</div>`,
    `<div class="actions">${badge(reservations.length+" kayıt")}${guest()?button("Oda ara","page","search"):
      '<input id="find" class="filter" type="search" aria-label="Rezervasyon ara" placeholder="Rez. ID, oda, durum ara…">'}</div>`));
}
async function stays() {
  const [list,services]=await Promise.all([api(staff+"/aktif"), api("/hizmetler")]);
  const add=list.length ? panel("Ek hizmet ekle",`<form id="service" class="fields wide">
    ${select("Konaklama","konaklama_id",activeOptions(list),selection)}
    ${select("Hizmet","ek_hizmet_id",services.map(s=>[s.ek_hizmet_id,s.hizmet_adi+" · "+money(s.birim_fiyat)]))}
    ${numeric("Adet","adet")}<button>Hesaba ekle</button></form>`) : "";
  render(add + panel("Aktif konaklamalar",table(["ID","Rez. ID","Misafir","Oda","Oda tipi","Gerçek giriş","Çıkış tarihi","Personel",""],
    list.map(r=>[h(r.konaklama_id),h(r.rezervasyon_id),h(r.misafir_adi),h(r.oda_numarasi),h(r.oda_tipi),h(time(r.gercek_giris_zamani)),
      h(fmt(r.cikis_tarihi)),h(r.islemi_acan_personel),button("Hesap","account",r.konaklama_id)])),
    '<span class="hint">VIEW · v_aktif_konaklama_ozeti</span>'));
}
async function rooms() {
  const list=await api(staff+"/odalar");
  render('<div class="metrics">'+["musait","dolu","temizlikte","bakimda"].map(key=>metric(statuses[key][0],list.filter(r=>r.durum===key).length,key==="musait",
    {musait:"door",dolu:"bed",temizlikte:"clean",bakimda:"warn"}[key])).join("")+"</div>"+
    '<small class="source">VIEW · v_oda_durumu</small>'+panel("Odalar ve temizlik",table(["ID","Oda","Kat","Tip","Kapasite","Oda durumu","Temizlik","Son temizlik kaydı"],
      list.map(r=>[h(r.oda_id),h(r.oda_numarasi),h(r.kat),h(r.tip_adi),h(r.kapasite),badge(r.durum),badge(r.temizlik_durumu),h(time(r.son_temizlik_tarihi))]))));
}
async function search() {
  filter ||= {giris_tarihi:today(),cikis_tarihi:today(1),odaTipiId:"",kisi_sayisi:1};
  const params=new URLSearchParams({giris:filter.giris_tarihi,cikis:filter.cikis_tarihi});
  if(filter.odaTipiId) params.set("odaTipiId",filter.odaTipiId);
  const [types,list]=await Promise.all([api("/oda-tipleri"),api("/musait-odalar?"+params)]);
  guestRooms=list.filter(r=>Number(r.kapasite)>=Number(filter.kisi_sayisi));
  const options=[["","Tüm tipler"],...types.map(t=>[t.oda_tipi_id,t.tip_adi])];
  const form=panel("Konaklama bilgileri",`<form id="search" class="fields">${dateFields(filter)}
    ${select("Oda tipi","odaTipiId",options,filter.odaTipiId,false)}${numeric("Kişi","kisi_sayisi",filter.kisi_sayisi)}
    <button>Oda ara</button></form>`);
  // İlk sırada farklı oda tiplerini yan yana karşılaştırın.
  const byType=new Map();
  for (const room of guestRooms) {
    if(!byType.has(room.oda_tipi_id)) byType.set(room.oda_tipi_id,[]);
    byType.get(room.oda_tipi_id).push(room);
  }
  const groups=Array.from(byType.values());
  const ordered=[];
  const rows=Math.max(0,...groups.map(group=>group.length));
  for (let i=0; i<rows; i++) {
    for (const group of groups) if(group[i]) ordered.push(group[i]);
  }
  const cards=ordered.map(r=>`<section class="panel room-card">
    <img src="${roomImage(r.oda_tipi_id)}" alt="" loading="lazy">
    <div class="room-body">
      <div class="row"><h2>Oda ${h(r.oda_numarasi)}</h2>${badge("Kat "+r.kat)}</div>
      <p class="hint">${h(r.tip_adi)} · ${h(r.kapasite)} kişilik</p>
      <p class="price">${h(money(r.gecelik_fiyat))} <small>/ ilk gece</small></p>
      ${button("Rezervasyon yap","reserve",r.oda_id,"")}
    </div>
  </section>`).join("");
  render(form + `<div class="row"><h2>${guestRooms.length} müsait oda</h2>
    <p class="hint">${h(fmt(filter.giris_tarihi))} – ${h(fmt(filter.cikis_tarihi))} · ${h(filter.kisi_sayisi)} kişi</p></div>`+
    (cards?`<div class="rooms">${cards}</div>`:`<p class="empty">Bu aramada müsait oda bulunamadı. Farklı tarihler veya bir başka oda tipi deneyin.</p>`));
}

// Yönetim formlarının alanları doğrudan API adlarıyla eşleşir.
const definitions={
  odalar:["Odalar","oda_id",[
    ["oda_numarasi","Oda numarası"],["kat","Kat","number"],["oda_tipi_id","Oda tipi","type"],
    ["durum","Durum",[["musait","Müsait"],["dolu","Dolu"],["temizlikte","Temizlikte"],["bakimda","Bakımda"]]]]],
  "oda-tipleri":["Oda tipleri","oda_tipi_id",[
    ["tip_adi","Tip adı"],["kapasite","Kapasite","positive"],["temel_fiyat","Temel fiyat","money"],["aciklama","Açıklama"]]],
  "sezon-fiyatlari":["Sezon fiyatları","sezon_fiyat_id",[
    ["oda_tipi_id","Oda tipi","type"],["baslangic_tarihi","Başlangıç","date"],["bitis_tarihi","Bitiş","date"],["gecelik_fiyat","Gecelik fiyat","money"]]],
  "ek-hizmetler":["Ek hizmetler","ek_hizmet_id",[
    ["hizmet_adi","Hizmet adı"],["birim_fiyat","Birim fiyat","money"]]],
  personel:["Personel","personel_id",[
    ["ad","Ad"],["soyad","Soyad"],["gorev","Görev",[["resepsiyon","Resepsiyon"],["kat_gorevlisi","Kat görevlisi"],["yonetici","Yönetici"]]],
    ["ise_giris_tarihi","İşe giriş","date"]]]
};
const adminPath=id=>"/admin/"+resource+(id?"/"+id:"");
async function manage(editId) {
  const [title,pk,fields]=definitions[resource];
  const types=fields.some(f=>f[2]==="type") ? (await api("/oda-tipleri")).map(t=>[t.oda_tipi_id,t.tip_adi]) : [];
  records=await api(adminPath());
  const row=records.find(r=>String(r[pk])===String(editId)) || {};
  const controls=fields.map(([key,label,type])=>{
    const val=row[key]??"";
    if(type==="type") return select(label,key,types,val);
    if(Array.isArray(type)) return select(label,key,type,val);
    if(type==="positive") return numeric(label,key,val||1);
    if(type==="money") return field(label,key,"number",val,'required min="0" step="0.01"');
    return field(label,key,type||"text",val,key==="aciklama"?"":"required");
  }).join("");
  const tabs=`<div class="tabs">${Object.entries(definitions).map(([k,[t]])=>
    `<button type="button" aria-pressed="${k===resource}" data-action="resource" data-id="${k}">${t}</button>`).join("")}</div>`;
  const form=panel(editId?"Kaydı düzenle · #"+editId:"Yeni kayıt",`<form class="fields" id="adminForm" data-id="${h(editId)}">
    ${controls}<button>${editId?"Güncelle":"Ekle"}</button></form>`,editId?button("Vazgeç","reload"):"");
  const rows=records.map(r=>[h(r[pk]),...fields.map(([key,,type])=>{
    const val=r[key];
    if (type==="date") return h(fmt(val));
    if (type==="money") return h(money(val));
    if (type==="type" || Array.isArray(type)) {
      const item=(type==="type"?types:type).find(([v])=>String(val)===String(v));
      return h(item?.[1]??val);
    }
    return h(val??"—");
  }),`<div class="actions">${button("Düzenle","edit",r[pk])}${button("Sil","delete",r[pk],"danger mini")}</div>`]);
  render(tabs+form+panel(title,table(["ID",...fields.map(f=>f[1]),"İşlemler"],rows),badge(records.length+" kayıt")));
}
async function report() {
  const [year,m]=month.split("-");
  const r=await api("/admin/rapor?yil="+year+"&ay="+Number(m));
  const date=new Date(Number(year),Number(m)-1,1).toLocaleDateString("tr-TR",{month:"long",year:"numeric"});
  const form=`<form class="summary" id="month">${field("Rapor dönemi","month","month",month,'min="1000-01" max="9998-12" required')}<button>Raporu getir</button></form>`;
  const occupancy=Number(r.doluluk_orani);
  const display=occupancy.toLocaleString("tr-TR",{maximumFractionDigits:2});
  const ratio=Math.min(100,Math.max(0,occupancy));
  const cancelRate=r.rezervasyon_sayisi ? (100*r.iptal_sayisi/r.rezervasyon_sayisi) : 0;
  render(`<div class="panel report-period"><h2>${h(date)}</h2>${form}</div>
    <div class="report">
      <section class="revenue">
        <span>${icon("wallet")} Toplam gelir</span><b>${h(money(r.toplam_gelir))}</b>
        <p>${h(r.odeme_sayisi)} kayıtlı ödeme</p>
      </section>
      <section class="panel donut">
        <div class="ring" style="--pct:${ratio}%" role="img" aria-label="Doluluk yüzde ${display}"><b>%${display}</b></div>
        <div><h2>Oda doluluğu</h2><p class="hint">Onaylı ve tamamlanan rezervasyonların planlanan gecelerine göre.</p></div>
      </section>
    </div>
    <div class="metrics">
       ${metric("Rezervasyon",r.rezervasyon_sayisi,false,"calendar")}
       ${metric("Konaklama",r.konaklama_sayisi,false,"bed")}
       ${metric("İptal",r.iptal_sayisi,false,"undo")}
       ${metric("İptal oranı","%"+cancelRate.toLocaleString("tr-TR",{maximumFractionDigits:1}),false,"chart")}
    </div>
    <small class="source">MySQL · sp_aylik_rapor</small>`);
}

function validDates(values) {
  if(values.giris_tarihi>=values.cikis_tarihi) throw new Error("Çıkış tarihi girişten sonra olmalı.");
}
async function submit(form) {
  const data=Object.fromEntries(new FormData(form));
  for(const input of form.querySelectorAll('input[type="number"]')) data[input.name]=Number(input.value);
  switch(form.id) {
    case "loginForm": return openPanel(await api("/auth/login","POST",data));
    case "registerForm": {
      const result=await api("/auth/register","POST",data);
      form.reset();
      if (result.token) return openPanel(result);
      loginTab(false); markDemo(""); $("username").value=data.username; $("password").value="";
      return;
    }
    case "booking":
      validDates(data);
      await api(reservationPath(),"POST",data);
      return bookings(data);
    case "service":
      data.konaklama_id=Number(data.konaklama_id); data.ek_hizmet_id=Number(data.ek_hizmet_id);
      await api(staff+"/hizmet","POST",data);
      return openAccount(data.konaklama_id);
    case "search":
      validDates(data); filter=data; return search();
    case "month": month=data.month; return report();
    case "adminForm":
      if(data.oda_tipi_id) data.oda_tipi_id=Number(data.oda_tipi_id);
      await api(adminPath(form.dataset.id),form.dataset.id?"PUT":"POST",data);
      return manage();
  }
}
function openAccount(id) {
  selection=Number(id); comparison=undefined;
  return show("checkout");
}
async function action(name,id) {
  switch(name) {
    case "login-tab": return loginTab(false);
    case "register-tab": return loginTab(true);
    case "demo": markDemo(id); showPassword(false); $("username").value=id; $("password").value="OtelDemo!26"; return;
    case "logout": return logout();
    case "page": return show(id);
    case "reload": comparison=undefined; return show(page);
    case "account": return openAccount(id);
    case "rollback": return charge(true);
    case "pay": return charge(false);
    case "checkin":
      await api(staff+"/checkin","POST",{rezervasyon_id:Number(id)});
      selection=undefined; comparison=undefined; return show("stays");
    case "reserve":{
      const room=guestRooms.find(r=>String(r.oda_id)===id);
      if(!room || !confirm(`Oda ${room.oda_numarasi} için ${fmt(filter.giris_tarihi)} – ${fmt(filter.cikis_tarihi)} tarihlerinde ${filter.kisi_sayisi} kişilik rezervasyon yapılsın mı?`)) return;
      const {giris_tarihi,cikis_tarihi,kisi_sayisi}=filter;
      await api(reservationPath(),"POST",{oda_id:Number(id),giris_tarihi,cikis_tarihi,kisi_sayisi});
      return show("history");
    }
    case "cancel":
      if (!confirm(`${id} numaralı rezervasyon iptal edilsin mi?`)) return;
      await api(reservationPath()+"/"+id,"DELETE"); return bookings();
    case "resource": resource=id; return manage();
    case "edit": window.scrollTo(0,0); return manage(id);
    case "delete":
      if (!confirm(`${definitions[resource][0]} listesindeki ${id} numaralı kayıt silinsin mi?`)) return;
      await api(adminPath(id),"DELETE"); return manage();
  }
}
document.addEventListener("submit",event=>{
  event.preventDefault(); run(()=>submit(event.target));
});
document.addEventListener("click",event=>{
  const btn=event.target.closest("button[data-action]");
  if(btn && !btn.disabled) run(()=>action(btn.dataset.action,btn.dataset.id));
});
document.addEventListener("change",event=>{
  if(event.target.name==="konaklama") run(()=>openAccount(event.target.value));
  if(event.target.name==="odeme_turu") payments=event.target.value;
});
document.addEventListener("input",event=>{
  if(event.target.id==="find") {
    const text=event.target.value.trim().toLocaleLowerCase("tr-TR");
    const matches=reservations.filter(r=>[r.rezervasyon_id,r.oda_numarasi,r.durum,statuses[r.durum]?.[0]].some(v=>String(v).toLocaleLowerCase("tr-TR").includes(text)));
    $("bookingRows").innerHTML=bookingRows(matches);
  }
});
