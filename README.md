# 커피 한 잔으로 배우는 Ruby, Rails, Rust — 예제

책 『커피 한 잔으로 배우는 Ruby, Rails, Rust』의 예제 파일이에요.

## 받기

```bash
git clone https://github.com/RosieOh/cafebook.git ~/cafebook
```

Git이 없으면 GitHub 화면의 **Code → Download ZIP**으로 받아요. 압축을 풀면 `cafebook-main` 폴더가 생기니 이름을 `cafebook`으로 바꿔 홈 폴더에 두세요(`mv ~/Downloads/cafebook-main ~/cafebook`). macOS에서는 터미널 `unzip` 대신 Finder에서 두 번 눌러 풀어야 한글 폴더 이름이 깨지지 않아요. ZIP으로 받았다면 실행 파일 권한을 다시 줘야 해요.

```bash
chmod +x ~/cafebook/예제/cafedesk/bin/* ~/cafebook/예제/ruby_orderstat/exe/*
```

## 들어 있는 것

| 폴더·파일 | 쓰는 곳 |
|---|---|
| `예제/orders.csv` | 세 부가 함께 쓰는 카페 주문 기록 10건 |
| `예제/orders_broken.csv` | 일부러 망가뜨린 줄을 더한 주문 기록 |
| `예제/ruby_orderstat/` | 1부 Ruby 완성본(주문 기록 집계 명령줄 도구) |
| `예제/cafedesk/` | 2부 Rails 완성본(주문·메모 웹 앱) |
| `예제/rust_orderstat/` | 3부 Rust 완성본(같은 집계 도구의 Rust판) |

각 폴더의 실행 방법은 책의 해당 장을 보세요(`cafedesk`는 폴더 안 README에도 적어 두었어요). 사람과 주문 기록은 모두 지어낸 것이에요.

## 라이선스

예제 코드는 MIT 라이선스예요(`LICENSE`). 학습과 업무에 자유롭게 써도 돼요.

## 기준 버전

Ruby 3.4 · Rails 8.1 · Rust 1.100(2024 에디션)
