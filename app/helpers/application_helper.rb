module ApplicationHelper
  STATUS_LABELS = {
    "pending_manager" => "Waiting for manager",
    "pending_finance" => "Waiting for finance",
    "approved" => "Approved",
    "rejected" => "Rejected"
  }.freeze

  def money(cents)
    number_to_currency(cents / 100r)
  end

  def status_badge(status)
    tag.span(STATUS_LABELS.fetch(status), class: "badge badge-#{status.dasherize.tr('_', '-')}")
  end

  def timestamp(time)
    tag.time(time.utc.strftime("%b %-d, %Y %H:%M UTC"), datetime: time.iso8601)
  end
end
