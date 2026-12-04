require 'faker'

FILE_TYPES = {
  'pdf'  => 'application/pdf',
  'png'  => 'image/png',
  'zip'  => 'application/zip',
  'docx' => 'application/vnd.openxmlformats-officedocument.wordprocessingml.document'
}.freeze

# Administrator account (created once)
User.find_or_create_by!(email: "admin@example.com") do |admin|
  admin.name = "Administrator"
  admin.username = "admin"
  admin.password = "Admin123!"
  admin.role = "admin"
end

80.times do
  first_name = Faker::Name.first_name.downcase
  last_name = Faker::Name.last_name.downcase
  random_number = rand(1..200)
  email = "#{last_name}.#{random_number}@osu.edu"
  username = "#{first_name}_#{last_name}_#{random_number}"
  # random numbers can collide; skip instead of crashing the whole seed
  next if User.exists?(email: email) || User.exists?(username: username)

  password = Faker::Internet.password(min_length: 8, max_length: 20)
  phone = Faker::PhoneNumber.phone_number

  # Create the user
  user = User.create!(
    name: "#{first_name} #{last_name}",
    username: username,
    email: email,
    phone: phone,
    password: password
  )
  puts "Created user: #{first_name} #{last_name} (#{email})"

  Address.create!(
    user: user,
    street: Faker::Address.street_address,
    city: Faker::Address.city,
    state: Faker::Address.state
  )

  # Create posts (and 0-3 attachments each) for every user
  5.times do
    post = Post.create!(
      title: Faker::Lorem.sentence,
      content: Faker::Lorem.paragraph,
      user: user
    )

    rand(0..3).times do
      ext = FILE_TYPES.keys.sample
      Attachment.create!(
        post: post,
        file_name: "#{Faker::Lorem.word}.#{ext}",
        file_type: FILE_TYPES[ext],
        file_size: rand(1_000..5_000_000)
      )
    end
  end
  puts "Created 5 posts for user: #{user.name}"
end
