// Reads the JSON endpoint and shows how much spend sits in each status.
// The list itself is rendered by Rails, so the page still works without this.

const STATUSES = ["pending_manager", "pending_finance", "approved", "rejected"] as const;
type Status = (typeof STATUSES)[number];

interface PurchaseRequest {
  id: number;
  amount_cents: number;
  status: Status;
}

interface Total {
  count: number;
  cents: number;
}

const LABELS: Record<Status, string> = {
  pending_manager: "With manager",
  pending_finance: "With finance",
  approved: "Approved",
  rejected: "Rejected",
};

const currency = new Intl.NumberFormat("en-US", { style: "currency", currency: "USD" });

// TypeScript types disappear at runtime, so data from the network is checked here.
function isPurchaseRequest(value: unknown): value is PurchaseRequest {
  if (typeof value !== "object" || value === null) return false;
  const item = value as Record<string, unknown>;
  return (
    typeof item.id === "number" &&
    typeof item.amount_cents === "number" &&
    STATUSES.some((status) => status === item.status)
  );
}

async function fetchRequests(url: string): Promise<PurchaseRequest[]> {
  const response = await fetch(url, { headers: { Accept: "application/json" } });
  if (!response.ok) throw new Error(`Request failed with ${response.status}`);

  const body = (await response.json()) as { purchase_requests?: unknown };
  if (!Array.isArray(body.purchase_requests) || !body.purchase_requests.every(isPurchaseRequest)) {
    throw new Error("Unexpected response shape");
  }
  return body.purchase_requests;
}

function totalFor(requests: PurchaseRequest[], status: Status): Total {
  const matching = requests.filter((request) => request.status === status);
  return { count: matching.length, cents: matching.reduce((sum, request) => sum + request.amount_cents, 0) };
}

function tile(status: Status, total: Total): HTMLElement {
  const element = document.createElement("div");
  element.className = "tile";
  const label = document.createElement("span");
  label.textContent = `${LABELS[status]} (${total.count})`;
  const amount = document.createElement("strong");
  amount.textContent = currency.format(total.cents / 100);
  element.append(label, amount);
  return element;
}

async function showSummary(container: HTMLElement): Promise<void> {
  try {
    const requests = await fetchRequests(container.dataset.url ?? "");
    container.replaceChildren(...STATUSES.map((status) => tile(status, totalFor(requests, status))));
  } catch (error) {
    console.error(error);
    container.textContent = "The summary could not be loaded.";
  }
}

const container = document.getElementById("spend-summary");
if (container) void showSummary(container);
