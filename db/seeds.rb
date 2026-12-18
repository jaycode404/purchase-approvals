# Invented people, vendors and amounts. Safe to run more than once.
return if User.exists?

ana   = User.create!(name: "Ana Torres", role: :requester)
ben   = User.create!(name: "Ben Carter", role: :requester)
maya  = User.create!(name: "Maya Singh", role: :manager)
_omar = User.create!(name: "Omar Haddad", role: :manager)
_lucy = User.create!(name: "Lucy Chen", role: :finance)
paul  = User.create!(name: "Paul Novak", role: :finance)

submit = lambda do |requester, vendor, description, amount, justification|
  SubmitPurchaseRequest.call(
    requester: requester,
    attributes: { vendor: vendor, description: description, amount: amount, justification: justification }
  ).tap { |request| raise request.errors.full_messages.to_sentence unless request.persisted? }
end

decide = lambda do |request, actor, decision, comment|
  result = DecidePurchaseRequest.call(request: request, actor: actor, decision: decision, comment: comment)
  raise result.error unless result.success?
end

chairs = submit.(ana, "Northwind Furniture", "Two desk chairs", "640.00", "Replacing two broken chairs in the support area.")
decide.(chairs, maya, "approve", "Fine, the old ones are unsafe.")

laptops = submit.(ben, "Bluepeak Computers", "Three developer laptops", "5,850.00", "New hires start in January.")
decide.(laptops, maya, "approve", "Headcount is confirmed.")

booth = submit.(ana, "Expo Central", "Conference booth", "3,200.00", "Booth for the spring trade show.")
decide.(booth, maya, "approve", "Good fit for the launch.")
decide.(booth, paul, "reject", "Over the events budget. Please resubmit next quarter.")

submit.(ben, "Papertrail Supplies", "Printer paper and toner", "180.50", "Monthly office restock.")
submit.(ana, "Clearview Analytics", "Annual dashboard licence", "2,400.00", "Replaces three separate reporting tools.")
submit.(maya, "Summit Training", "Team workshop", "950.00", "Incident response practice for the team.")
