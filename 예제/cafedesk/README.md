# cafedesk

이 책 2부의 예제 앱입니다. 카페 매장의 주문 기록을 보고, 메모를 남기고, 하루 집계를 냅니다. Ruby 3.4, Rails 8.1, SQLite를 씁니다.

```sh
bundle install
bin/rails db:prepare   # DB를 만들고 실습 데이터를 넣습니다
bin/rails server       # 화면
bin/jobs               # 다른 터미널에서. 집계 잡을 처리합니다
bin/rails test         # 테스트
bin/rails test:system  # Chrome이 필요합니다
```

실습 계정은 `db/seeds.rb`에 있습니다. `minji@example.com`은 바리스타, `manager@example.com`은 매장 관리자, `admin@example.com`은 전체 관리자입니다.

실습 데이터를 처음으로 되돌리려면 서버를 끄고 `storage/development*.sqlite3`를 지운 다음 `bin/rails db:prepare`를 다시 실행하세요.

`config/master.key`와 `storage/`의 DB 파일은 다른 사람에게 주지 마세요.
