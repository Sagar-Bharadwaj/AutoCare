const page = window.AUTOCARE_PAGE;
const resourceMap = {
  customers:"customers", vehicles:"vehicles", appointments:"appointments", staff:"staff",
  services:"services", "work-orders":"work-orders", inventory:"inventory",
  suppliers:"suppliers", invoices:"invoices", history:"history", reports:"history"
};
const fields = {
  customers:[["first_name","First name"],["last_name","Last name"],["phone","Phone"],["email","Email"],["address","Address"]],
  vehicles:[["customer_id","Customer ID"],["registration_number","Registration"],["make","Make"],["model","Model"],["manufacture_year","Year"],["vin","VIN"],["color","Color"]],
  appointments:[["customer_id","Customer ID"],["vehicle_id","Vehicle ID"],["appointment_datetime","Date & time"],["status","Status"],["notes","Notes"]],
  staff:[["first_name","First name"],["last_name","Last name"],["phone","Phone"],["email","Email"],["position","Position"],["is_mechanic","Mechanic (1/0)"]],
  services:[["category_id","Category ID"],["service_name","Service name"],["description","Description"],["standard_price","Price"],["estimated_minutes","Minutes"]],
  "work-orders":[["appointment_id","Appointment ID"],["vehicle_id","Vehicle ID"],["mechanic_id","Mechanic ID"],["status","Status"],["odometer_reading","Odometer"],["customer_notes","Notes"]],
  inventory:[["part_code","Part code"],["part_name","Part name"],["description","Description"],["unit_price","Unit price"],["current_stock","Current stock"],["reorder_level","Reorder level"]],
  suppliers:[["supplier_name","Supplier name"],["contact_name","Contact"],["phone","Phone"],["email","Email"],["address","Address"]],
  invoices:[["work_order_id","Work order ID"],["invoice_number","Invoice number"],["invoice_date","Invoice date"],["subtotal","Subtotal"],["tax_amount","Tax"],["discount_amount","Discount"],["total_amount","Total"],["status","Status"]]
};

let rows = [];
const container = document.getElementById("tableContainer");
const searchInput = document.getElementById("searchInput");
const recordCount = document.getElementById("recordCount");
const resource = resourceMap[page];

async function loadRecords() {
  container.innerHTML = '<div class="loading-state">Loading records…</div>';
  try {
    const response = await fetch(`/api/${resource}`);
    if (!response.ok) throw new Error("Unable to load records");
    rows = await response.json();
    renderRows(rows);
  } catch (error) {
    container.innerHTML = `<div class="alert alert-danger">${error.message}</div>`;
  }
}

function renderRows(data) {
  recordCount.textContent = `${data.length} record${data.length===1?"":"s"}`;
  if (!data.length) { container.innerHTML='<div class="empty-state">No records found</div>'; return; }
  const keys = Object.keys(data[0]).filter(k=>k!=="password_hash");
  container.innerHTML = `<table class="table table-hover mb-0"><thead><tr>${keys.map(k=>`<th>${k.replaceAll("_"," ")}</th>`).join("")}<th></th></tr></thead><tbody>${data.map(row=>{
    const idKey = Object.keys(row).find(k=>k.endsWith("_id"));
    return `<tr>${keys.map(k=>`<td>${row[k] ?? ""}</td>`).join("")}<td>${idKey?`<button class="btn btn-link btn-sm text-danger delete-row" data-id="${row[idKey]}">Delete</button>`:""}</td></tr>`;
  }).join("")}</tbody></table>`;
  container.querySelectorAll(".delete-row").forEach(button => button.addEventListener("click", ()=>deleteRow(button.dataset.id)));
}

async function deleteRow(id) {
  if (!confirm("Delete this record? This action cannot be undone.")) return;
  const response = await fetch(`/api/${resource}/${id}`, {method:"DELETE"});
  if (response.ok) loadRecords();
  else alert((await response.json()).error || "Delete failed");
}

searchInput.addEventListener("input", ()=>{
  const term=searchInput.value.toLowerCase();
  renderRows(rows.filter(row=>Object.values(row).some(value=>String(value??"").toLowerCase().includes(term))));
});

const addButton = document.getElementById("addButton");
const recordForm = document.getElementById("recordForm");
const modalElement = document.getElementById("recordModal");
const modal = bootstrap.Modal.getOrCreateInstance(modalElement);

if (!fields[page]) addButton.style.display="none";
else addButton.addEventListener("click", ()=>{
  recordForm.innerHTML = fields[page].map(([name,label]) =>
    `<div class="mb-3"><label class="form-label">${label}</label><input class="form-control" name="${name}" required></div>`
  ).join("") + '<button class="btn btn-primary w-100" type="submit">Save record</button>';
  modal.show();
});

recordForm.addEventListener("submit", async event=>{
  event.preventDefault();
  const data = Object.fromEntries(new FormData(recordForm).entries());
  const numericFields = ["customer_id","vehicle_id","manufacture_year","mechanic_id","odometer_reading","category_id","standard_price","estimated_minutes","unit_price","current_stock","reorder_level","subtotal","tax_amount","discount_amount","total_amount","is_mechanic","appointment_id","work_order_id"];
  numericFields.forEach(name=>{ if (data[name] !== undefined && data[name] !== "") data[name]=Number(data[name]); });
  const response=await fetch(`/api/${resource}`,{method:"POST",headers:{"Content-Type":"application/json"},body:JSON.stringify(data)});
  if (response.ok) { modal.hide(); recordForm.reset(); loadRecords(); }
  else alert((await response.json()).error || "Unable to save record");
});

loadRecords();
