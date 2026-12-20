# You might look at this and think "What the heck is this, and what moron made it?".
# Which is fair, this is a moronic approach, but it was fun to put together at least.
#
# AI scrapers are getting worse and worse, they are even bypassing Cloudflare's evil eye.
# The goal here is to add our own challenge solution to at least fool bots into thinking
# they got to an invalid page. After all, it isn't much of a firewall when the request
# is still processed by the very same server. It's really just a way to block the bot from
# accessing the content, while also sending an error code their way.
#
# A user is shown a set of 9 heroes, of which they must select 3 tanks. If they succeed
# they get to browse the page normally, if they fail they get blocked from any page
# with the same challenge for some time. From there they are given a straight 401 status
# without any content. The challenge itself is already presented with a 403 status code
# to attempt to stop bots from bothering with indexing it, and possibly accept they are
# hitting useless pages.
# The challenge itself will likely never be performed by bots, so a failure state might not
# even be relevant, but it's a second line of defense of some sort. I am thinking of just
# adding a simple "continue" button and a honeypot to do away with the challenge itself.
#
# It is entirely possible real users gets accidentally blocked. The result is saved in cache,
# and they will remain blocked as long as the cache entry exists. They won't be blocked from
# pages without a challenge. The idea right now is to only challenge highly specific search
# pages. Like with 3+ filters active at a time. The sort of page most users will never
# access, but bots are all to eager to index and there's just sooo many of them.
#
# So yes, this is stupid, I know, but I want to give it a try, damnit.

module ChallengeHelper
  def possibly_render_challenge
    return if current_user.present?
    return if !request.format.html? && !request.format.text?

    stored_result = stored_challenge_result

    return true if stored_result == true
    reject_by_challenge and return if stored_result == false
    reject_by_challenge and return if increment_challenge_attempt_count > 5

    heroes_by_role = heroes.group_by { |item| item["role"] }

    heroes_tank = heroes_by_role["Tank"].sample(3)
    heroes_damage = heroes_by_role["Damage"].sample(3)
    heroes_support = heroes_by_role["Support"].sample(3)

    @key = challenge_key_by_hero_slugs(heroes_tank.map { |hero| hero_name_to_slug(hero["name"]) })
    @heroes = (heroes_tank + heroes_damage + heroes_support).shuffle
    @return_to = request.referrer

    render "challenge/show", status: :forbidden
  end

  def challenge_key_by_hero_slugs(slugs, encrypted = true)
    sorted_slugs = slugs.sort_by { |slug| slug }.join("")
    Base64.encode64(sorted_slugs).strip
  end

  def challenge_result_cache_key
    "challenge_result_#{request.ip}"
  end

  def challenge_attempt_cache_key
    "challenge_attempt_count_#{request.ip}"
  end

  def stored_challenge_result
    Rails.cache.read(challenge_result_cache_key)
  end

  def store_challenge_result(success)
    Rails.cache.write(challenge_result_cache_key, success, expires_in: success ? 1.day : 30.minutes)
  end

  def increment_challenge_attempt_count
    count = (Rails.cache.read(challenge_attempt_cache_key) || 0) + 1

    Rails.cache.write(challenge_attempt_cache_key, count, expires_in: 30.minutes)

    count
  end

  def reject_by_challenge
    head :unauthorized
  end
end
