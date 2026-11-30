require "test_helper"

class AttachmentTest < ActiveSupport::TestCase
  def attachment_with(width:, height:)
    attachment = posts(:one).attachments.new
    attachment.file.attach(io: file_fixture("landscape.jpg").open, filename: "photo.jpg")
    attachment.file.blob.metadata.merge!(width: width, height: height) if width
    attachment
  end

  test "reads dimensions from analyzed metadata" do
    attachment = attachment_with(width: 4000, height: 3000)

    assert attachment.dimensions?
    assert_not attachment.portrait?
    assert_equal [ 1600, 1200 ], attachment.display_dimensions
  end

  test "portrait photos" do
    assert attachment_with(width: 3000, height: 4000).portrait?
  end

  test "small photos are not scaled up" do
    assert_equal [ 800, 600 ], attachment_with(width: 800, height: 600).display_dimensions
  end

  test "treated as square until analyzed" do
    attachment = attachment_with(width: nil, height: nil)

    assert_not attachment.dimensions?
    assert_equal 1.0, attachment.aspect_ratio
    assert_equal [ 1600, 1600 ], attachment.display_dimensions
  end
end
