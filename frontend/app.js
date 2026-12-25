const API_BASE = "http://localhost:8080/api";
let jwtToken = "";

const authStatus = document.getElementById("authStatus");
const formFeedback = document.getElementById("formFeedback");
const rezervasyonBody = document.getElementById("rezervasyonBody");

document.getElementById("loginForm").addEventListener("submit", async (e) => {
  e.preventDefault();
  const payload = {
    username: document.getElementById("username").value.trim(),
    role: document.getElementById("role").value.trim()
  };

  const res = await fetch(`${API_BASE}/auth/login`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(payload)
  });

  if (!res.ok) {
    authStatus.textContent = "Giriş başarısız.";
    return;
  }

  const data = await res.json();
  jwtToken = data.token || "";
  authStatus.textContent = `Giriş başarılı: ${data.username} (${data.role})`;
  await rezervasyonlariYukle();
});

document.getElementById("rezervasyonForm").addEventListener("submit", async (e) => {
  e.preventDefault();
  const payload = {
    misafir_id: Number(document.getElementById("misafirId").value),
    oda_id: Number(document.getElementById("odaId").value),
    giris_tarihi: document.getElementById("girisTarihi").value,
    cikis_tarihi: document.getElementById("cikisTarihi").value,
    kisi_sayisi: Number(document.getElementById("kisiSayisi").value)
  };

  const res = await fetch(`${API_BASE}/resepsiyon/rezervasyonlar`, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      ...(jwtToken ? { Authorization: `Bearer ${jwtToken}` } : {})
    },
    body: JSON.stringify(payload)
  });

  const data = await res.json().catch(() => ({}));
  if (res.status === 409) {
    formFeedback.textContent = data.hata || "Seçilen tarihlerde oda dolu (çakışma var).";
    return;
  }
  if (!res.ok) {
    formFeedback.textContent = "Kayıt sırasında hata oluştu.";
    return;
  }

  formFeedback.textContent = data.mesaj || "Rezervasyon oluşturuldu.";
  await rezervasyonlariYukle();
});

document.getElementById("refreshBtn").addEventListener("click", rezervasyonlariYukle);

async function rezervasyonlariYukle() {
  const res = await fetch(`${API_BASE}/resepsiyon/rezervasyonlar`, {
    headers: jwtToken ? { Authorization: `Bearer ${jwtToken}` } : {}
  });
  if (!res.ok) return;

  const list = await res.json();
  rezervasyonBody.innerHTML = list.map((r) => `
    <tr>
      <td>${r.rezervasyon_id ?? ""}</td>
      <td>${r.misafir_id ?? ""}</td>
      <td>${r.oda_id ?? ""}</td>
      <td>${r.giris_tarihi ?? ""}</td>
      <td>${r.cikis_tarihi ?? ""}</td>
      <td>${r.kisi_sayisi ?? ""}</td>
      <td>${r.durum ?? ""}</td>
    </tr>
  `).join("");
}
