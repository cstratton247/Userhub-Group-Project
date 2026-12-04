module ReportsHelper
  # Friday, August 7, 2026 -- same format as the report samples.
  def long_date(date)
    date&.strftime('%A, %B %-d, %Y')
  end

  # "123 Main St, Ohio" -- the short form used in the Master Report.
  def short_address(user)
    address = user.address
    address ? "#{address.street}, #{address.state}" : 'N/A'
  end
end
