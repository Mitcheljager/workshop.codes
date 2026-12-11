# See ChallengeHelper for some background

class ChallengeController < ApplicationController
  include ChallengeHelper

  def submit
    slugs = challenge_params[:heroes].select { |hero| hero != "0" }
    key = challenge_params[:key]

    store_challenge_result(key == challenge_key_by_hero_slugs(slugs))

    redirect_to(request.referrer)
  end

  private

  def challenge_params
    params.require(:challenge).permit(:key, heroes: [])
  end
end
