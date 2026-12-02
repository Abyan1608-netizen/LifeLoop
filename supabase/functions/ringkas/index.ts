// Fungsi Supabase: meringkas materi dan membuat kartu hafalan dengan Claude.
// Kunci Claude disimpan sebagai secret di server, tidak pernah ada di aplikasi.
//   supabase secrets set ANTHROPIC_API_KEY=sk-ant-...
//   supabase functions deploy ringkas

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

function balas(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...cors, "Content-Type": "application/json" },
  });
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });

  const kunci = Deno.env.get("ANTHROPIC_API_KEY");
  if (!kunci) return balas({ galat: "ANTHROPIC_API_KEY belum diatur" }, 500);

  let mode = "";
  let isi = "";
  try {
    const b = await req.json();
    mode = String(b.mode ?? "");
    isi = String(b.isi ?? "").slice(0, 20000);
  } catch {
    return balas({ galat: "Permintaan tidak valid" }, 400);
  }
  if (!isi.trim()) return balas({ galat: "Materi kosong" }, 400);

  let perintah: string;
  if (mode === "ringkasan") {
    perintah =
      "Ringkas materi belajar berikut dalam bahasa Indonesia. Tulis 5 sampai 8 poin singkat " +
      "yang paling penting, tiap poin diawali tanda '- ', lalu satu kalimat 'Intinya: ...'. " +
      "Balas HANYA JSON: {\"ringkasan\": \"...\"}.\n\nMateri:\n" + isi;
  } else if (mode === "kartu") {
    perintah =
      "Buat 8 sampai 12 kartu hafalan dalam bahasa Indonesia dari materi berikut. " +
      "Tiap kartu berisi pertanyaan singkat (depan) dan jawaban singkat (belakang). " +
      "Balas HANYA JSON: {\"kartu\": [{\"depan\": \"...\", \"belakang\": \"...\"}]}.\n\nMateri:\n" + isi;
  } else {
    return balas({ galat: "Mode tidak dikenal" }, 400);
  }

  const r = await fetch("https://api.anthropic.com/v1/messages", {
    method: "POST",
    headers: {
      "x-api-key": kunci,
      "anthropic-version": "2023-06-01",
      "content-type": "application/json",
    },
    body: JSON.stringify({
      model: "claude-haiku-5-5",
      max_tokens: 2000,
      messages: [{ role: "user", content: perintah }],
    }),
  });
  if (!r.ok) return balas({ galat: "Claude menolak permintaan", status: r.status }, 502);

  const data = await r.json();
  const teks: string = data?.content?.[0]?.text ?? "";
  const awal = teks.indexOf("{");
  const akhir = teks.lastIndexOf("}");
  if (awal < 0 || akhir < awal) return balas({ galat: "Jawaban tidak terbaca" }, 502);
  try {
    return balas(JSON.parse(teks.slice(awal, akhir + 1)));
  } catch {
    return balas({ galat: "Jawaban tidak terbaca" }, 502);
  }
});
