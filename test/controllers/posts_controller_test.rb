require "test_helper"

class PostsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @account = accounts(:default)
    @post = posts(:one)
    sign_in_as users(:chandra)
  end

  test "requires sign in" do
    delete session_path
    get posts_path
    assert_redirected_to new_session_path
  end

  test "feed previews the first photo with dimensions and links to the rest" do
    add_photo(@post, :landscape)
    add_photo(@post, :portrait)
    add_photo(@post, :portrait)

    get posts_path

    assert_response :success
    assert_select "##{dom_id(@post)} img.photo", 1
    assert_select "##{dom_id(@post)} img.photo[width='1200'][height='800']"
    assert_select "##{dom_id(@post)} .feed-photos__more", "+2 more"
  end

  test "feed previews only the first photo, even when the first two are portrait" do
    add_photo(@post, :portrait)
    add_photo(@post, :portrait)

    get posts_path

    assert_select "##{dom_id(@post)} img.photo", 1
    assert_select "##{dom_id(@post)} a.feed-photos[href=?]", post_path(@post)
    assert_select "##{dom_id(@post)} .feed-photos__more", "+1 more"
  end

  test "feed crops very tall photos to 4:5" do
    attachment = add_photo(@post, :portrait)
    attachment.file.blob.update!(metadata: attachment.file.blob.metadata.merge(width: 1000, height: 2000))

    get posts_path
    assert_select "##{dom_id(@post)} img.photo--cropped[width='800'][height='1000']"

    get post_path(@post)
    assert_select "img.photo--cropped", 0
  end

  test "message comes after the photos" do
    add_photo(@post, :landscape)

    get posts_path
    assert_select "##{dom_id(@post)} .feed-photos + .post-message", "First post"

    get post_path(@post)
    assert_select ".photos + .post-message", "First post"
  end

  test "post page shows every photo, one per row, and the header" do
    3.times { add_photo(@post, :portrait) }

    get post_path(@post)

    assert_response :success
    assert_select ".photos > img.photo:not(.photo--cropped)", 3
    assert_select ".site-header__name", "Jens’s photos"
    assert_select ".site-header__account a", 0
    assert_select ".site-header__account button", "Sign out"
  end

  test "photos are served through the app, not redirected" do
    add_photo(@post, :landscape)

    get post_path(@post)

    assert_select "img.photo[src*='/rails/active_storage/representations/proxy/']"
  end

  test "unanalyzed photos are square placeholders" do
    attachment = add_photo(@post)
    attachment.file.blob.update!(metadata: { identified: true })

    get post_path(@post)

    assert_select "img.photo--pending[width='1600'][height='1600']"
  end

  test "feed has like buttons when likes are on" do
    @account.update!(enable_reactions: true)
    Reaction.create!(user: users(:chandra), reactable: @post)

    get posts_path

    assert_select "##{dom_id(@post)} .pill-button[aria-pressed='true']", text: "Liked"
    assert_select "##{dom_id(posts(:two))} .pill-button[aria-pressed='false']", text: "Like"
    assert_select "##{dom_id(@post)} .post-footer__summary", text: "Liked by You"
    assert_select "##{dom_id(posts(:two))} .post-footer__summary", 0
  end

  test "the owner sees Manage site in the header" do
    delete session_path
    sign_in_as users(:jens)

    get posts_path

    assert_select ".site-header__account a[href=?]", admin_root_path, text: "Manage site"
  end

  test "likes and comments are hidden when turned off" do
    get post_path(@post)

    assert_select ".post-footer", 0
    assert_select "#comments", 0
  end

  test "comments section with form when on" do
    @account.update!(enable_comments: true)
    Comment.create!(user: users(:jens), commentable: @post, body: "So pretty!")

    get post_path(@post)

    assert_select "#comments .comment", text: /So pretty!/
    assert_select "#comments textarea[name=?]", "comment[body]"
  end

  test "likes show a count and who liked it when on" do
    @account.update!(enable_reactions: true)
    Reaction.create!(user: users(:jens), reactable: @post)

    get post_path(@post)

    assert_select ".pill-button[aria-pressed='false']", text: "Like"
    assert_select ".post-footer__summary", "Liked by Jens"
    assert_select ".post-footer a", text: "Comment", count: 0
  end

  test "footer shows the comment count and links to the comment box" do
    @account.update!(enable_comments: true, enable_reactions: true)
    Comment.create!(user: users(:jens), commentable: @post, body: "So pretty!")
    Reaction.create!(user: users(:chandra), reactable: @post)

    get post_path(@post)
    assert_select ".post-footer a.pill-button[href='#comment-box']", text: "Comment"
    assert_select ".post-footer__summary", text: /\ALiked by You · 1 comment\z/
    assert_select "textarea#comment-box"

    get posts_path
    assert_select "##{dom_id(@post)} .post-footer a.pill-button[href=?]", post_path(@post, anchor: "comments")
    assert_select "##{dom_id(@post)} .post-footer__summary a[href=?]", post_path(@post, anchor: "comments"), text: "1 comment"
  end

  test "post page links to newer and older posts" do
    posts(:one).update!(created_at: 2.days.ago)
    posts(:two).update!(created_at: 1.day.ago)

    get post_path(posts(:one))

    assert_select ".post-nav__newer[href=?]", post_path(posts(:two))
    assert_select ".post-nav__older", 0
  end
end
