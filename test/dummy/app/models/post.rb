class Post < ApplicationRecord
  belongs_to :account
  has_one_attached :cover
  has_rich_text :body
end
