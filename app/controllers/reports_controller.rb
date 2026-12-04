require 'csv'

# Administrator reports: Master Report, User Detail Report and Post Report.
# Every report renders as HTML and can be exported as CSV (append .csv to the URL).
class ReportsController < ApplicationController
  before_action :require_login
  before_action :require_admin
  before_action :set_report_info
  before_action :set_report_user, only: %i[user_detail posts]

  # GET /admin/reports
  def index
    @users = User.order(:username)
  end

  # GET /admin/reports/master(.csv)?q=term
  def master
    @users = User.search(params[:q]).includes(:address).order(:id).to_a

    # Hash of { user_id => number_of_posts }, built with one GROUP BY query
    # instead of one COUNT query per user.
    @post_counts = Post.group(:user_id).count

    respond_to do |format|
      format.html
      format.csv { send_csv(master_rows, 'master_report') }
    end
  end

  # GET /admin/reports/user(.csv)?user_id=1
  def user_detail
    return redirect_to(admin_reports_path, alert: 'Please choose a user.') unless @user

    @posts = @user.posts.order(:id).to_a

    respond_to do |format|
      format.html
      format.csv { send_csv(user_detail_rows, "user_#{@user.id}_report") }
    end
  end

  # GET /admin/reports/posts(.csv)            -> every post
  # GET /admin/reports/posts(.csv)?user_id=1  -> one user's posts
  def posts
    scope  = @user ? @user.posts : Post.all
    @posts = scope.includes(:user, :attachments).order(:id).to_a
    @total_attachments = @posts.sum { |post| post.attachments.size }

    respond_to do |format|
      format.html
      format.csv { send_csv(post_rows, @user ? "user_#{@user.id}_post_report" : 'post_report') }
    end
  end

  private

  def set_report_info
    @report_date = Date.current
    @admin_name  = current_user.name
  end

  # user_id is optional for the post report but an unknown id is an error.
  def set_report_user
    return if params[:user_id].blank?

    @user = User.includes(:address).find_by(id: params[:user_id])
    redirect_to admin_reports_path, alert: 'User not found.' unless @user
  end

  # ---------- CSV export ----------

  def report_heading(title)
    [[title], ['Date', helpers.long_date(@report_date), 'Admin', @admin_name], []]
  end

  def master_rows
    rows = report_heading('Master Report')
    rows << ['User ID', 'Username', 'Email', 'Address', 'Number of Posts']
    @users.each do |user|
      rows << [user.id, user.username, user.email,
               helpers.short_address(user), @post_counts.fetch(user.id, 0)]
    end
    rows << []
    rows << ['Total Users', @users.size]
  end

  def user_detail_rows
    address = @user.address
    rows = report_heading('User Detail Report')
    rows << ['User ID', @user.id, 'Username', @user.username]
    rows << ['Email', @user.email]
    rows << ['Street', address&.street || 'N/A', 'City', address&.city || 'N/A',
             'State', address&.state || 'N/A']
    rows << []
    rows << ['Post ID', 'Title', 'Created Date', 'Updated Date']
    @posts.each do |post|
      rows << [post.id, post.title, helpers.short_date(post.created_at), helpers.short_date(post.updated_at)]
    end
    rows << []
    rows << ['Number of Posts', @posts.size]
  end

  def post_rows
    rows = report_heading(@user ? "Post Report - #{@user.username}" : 'Post Report')
    rows << ['Post ID', 'Title', 'Author', 'Created Date', 'Updated Date', 'Attachments', '#']
    @posts.each do |post|
      names = post.attachments.map(&:file_name)
      rows << [post.id, post.title, post.user.username,
               helpers.short_date(post.created_at), helpers.short_date(post.updated_at),
               names.any? ? names.join(', ') : 'None', names.size]
    end
    rows << []
    rows << ['Total Number of Attachments', @total_attachments]
  end

  def send_csv(rows, name)
    csv = CSV.generate do |out|
      rows.each { |row| out << row.map { |cell| csv_safe(cell) } }
    end
    send_data csv, filename: "#{name}_#{@report_date.iso8601}.csv",
                   type: 'text/csv', disposition: 'attachment'
  end

  # Stops spreadsheet formula injection: a user could name a post "=HYPERLINK(...)"
  # and Excel would run it when the admin opens the export.
  def csv_safe(value)
    return value unless value.is_a?(String)

    value.start_with?('=', '+', '-', '@', "\t", "\r") ? "'#{value}" : value
  end
end
