module PostsHelper
  # 08/01/2026 -- same format as the Administrator report samples.
  def short_date(time)
    time&.strftime('%m/%d/%Y')
  end

  def file_size_label(bytes)
    number_to_human_size(bytes)
  end

  def attachment_slots_left(post)
    Attachment::MAX_PER_POST - post.attachments.size
  end
end
