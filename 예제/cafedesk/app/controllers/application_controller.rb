class ApplicationController < ActionController::Base
  include Authentication
  include Authorization

  # webp 이미지, import map, CSS 중첩 등을 지원하는 최신 브라우저만 받는다
  allow_browser versions: :modern

  # import map이 바뀌면 HTML 캐시도 새로 만든다
  stale_when_importmap_changes
end
