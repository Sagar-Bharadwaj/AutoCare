const money = new Intl.NumberFormat("en-IN", { style:"currency", currency:"INR", maximumFractionDigits:0 });
const chartColors = ["#2878bd","#63a3cf","#91bdd8","#b9d5e8","#dceaf4","#6d7fb3"];

async function getJson(url) {
  const response = await fetch(url);
  if (!response.ok) throw new Error("Unable to load " + url);
  return response.json();
}

function text(id, value) { document.getElementById(id).textContent = value; }

async function loadDashboard() {
  try {
    const [overview, revenue, statuses, categories, mechanics] = await Promise.all([
      getJson("/api/analytics/overview"),
      getJson("/api/analytics/monthly-revenue"),
      getJson("/api/analytics/work-orders"),
      getJson("/api/analytics/category-revenue"),
      getJson("/api/analytics/mechanics")
    ]);
    text("kpiCustomers", overview.total_customers);
    text("kpiVehicles", overview.total_vehicles);
    text("kpiWorkOrders", overview.total_work_orders);
    text("kpiCompleted", overview.completed_work_orders);
    text("kpiRevenue", money.format(overview.invoiced_revenue));
    text("kpiPending", money.format(overview.pending_payments));

    new Chart(document.getElementById("revenueChart"), {
      type:"line",
      data:{ labels:revenue.map(x=>x.month), datasets:[{label:"Revenue",data:revenue.map(x=>x.invoiced_revenue),borderColor:"#2878bd",backgroundColor:"rgba(40,120,189,.12)",fill:true,tension:.35}] },
      options:{responsive:true,plugins:{legend:{display:false}},scales:{y:{beginAtZero:true}}}
    });
    new Chart(document.getElementById("statusChart"), {
      type:"doughnut",
      data:{labels:statuses.map(x=>x.status),datasets:[{data:statuses.map(x=>x.total),backgroundColor:chartColors}]},
      options:{responsive:true}
    });
    new Chart(document.getElementById("categoryChart"), {
      type:"bar",
      data:{labels:categories.map(x=>x.category_name),datasets:[{label:"Revenue",data:categories.map(x=>x.revenue),backgroundColor:"#2878bd",borderRadius:5}]},
      options:{responsive:true,indexAxis:"y",plugins:{legend:{display:false}}}
    });
    document.getElementById("mechanicList").innerHTML = mechanics.map(m =>
      `<div class="compact-item"><span>${m.mechanic_name}</span><strong>${m.completed_jobs} jobs</strong></div>`
    ).join("") || '<div class="empty-state">No mechanic data</div>';
  } catch (error) {
    document.getElementById("kpiGrid").insertAdjacentHTML("afterend", `<div class="alert alert-warning mt-3">${error.message}</div>`);
  }
}
loadDashboard();
