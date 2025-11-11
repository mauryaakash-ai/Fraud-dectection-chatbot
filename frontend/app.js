const api = "http://127.0.0.1:8000";
const form = document.getElementById("txnForm");
const out = document.getElementById("result");

form.addEventListener("submit", async (e) => {
  e.preventDefault();
  const data = Object.fromEntries(new FormData(form).entries());
  data.amount = parseFloat(data.amount);
  data.ml_score = parseFloat(data.ml_score);

  const res = await fetch(api + "/transactions", {
    method: "POST",
    headers: {"Content-Type":"application/json"},
    body: JSON.stringify(data)
  });
  const json = await res.json();
  if (json.txn_id) {
    const chatRes = await fetch(api + "/chatbot", {
      method: "POST",
      headers: {"Content-Type":"application/json"},
      body: JSON.stringify({transaction_id: json.txn_id, audience: "agent"})
    });
    const chatJson = await chatRes.json();
    out.textContent = JSON.stringify(chatJson, null, 2);
  } else {
    out.textContent = JSON.stringify(json, null, 2);
  }
});
