class Share < ApplicationRecord
  belongs_to :circle
  belongs_to :shareable, polymorphic: true
end
