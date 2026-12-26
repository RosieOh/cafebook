//! 완성된 실행 파일을 진짜로 띄워 확인한다.

use std::path::PathBuf;
use std::process::Command;

const EXPECTED: &str = "\
bakery 전체=2 완성=2 취소율=0.0% 평균제조=150초
blended 전체=3 완성=2 취소율=33.3% 평균제조=298초
coffee 전체=5 완성=3 취소율=40.0% 평균제조=230초
합계 전체=10 완성=7 취소율=30.0% 평균제조=226초
";

fn sample(name: &str) -> String {
    let path = PathBuf::from(env!("CARGO_MANIFEST_DIR"))
        .join("..")
        .join(name);
    path.to_str().unwrap().to_string()
}

fn run(args: &[&str]) -> (i32, String, String) {
    let output = Command::new(env!("CARGO_BIN_EXE_orderstat"))
        .args(args)
        .output()
        .unwrap();
    (
        output.status.code().unwrap(),
        String::from_utf8(output.stdout).unwrap(),
        String::from_utf8(output.stderr).unwrap(),
    )
}

#[test]
fn 정상_파일() {
    assert_eq!(
        run(&[&sample("orders.csv")]),
        (0, EXPECTED.to_string(), String::new())
    );
}

#[test]
fn 깨진_줄은_건너뛰고_실제_줄_번호로_알린다() {
    let (code, out, err) = run(&[&sample("orders_broken.csv")]);
    assert_eq!(code, 0);
    assert_eq!(out, EXPECTED);
    assert_eq!(
        err,
        "건너뜀 12행: wait_sec가 숫자가 아님: \"abc\"\n건너뜀 13행: 칸이 7개여야 하는데 3개\n"
    );
}

#[test]
fn 파일이_없으면_종료코드_1() {
    assert_eq!(
        run(&["nope.csv"]),
        (1, String::new(), "파일이 없어요: nope.csv\n".to_string())
    );
}

#[test]
fn 폴더를_주면_종료코드_1() {
    let (code, out, err) = run(&[&sample("")]);
    assert_eq!((code, out.as_str()), (1, ""));
    assert!(err.starts_with("읽을 수 없어요"), "{err}");
}

#[test]
fn 인자가_하나가_아니면_사용법을_알린다() {
    let usage = (1, String::new(), "사용법: orderstat 파일.csv\n".to_string());
    assert_eq!(run(&[]), usage);
    assert_eq!(run(&["a.csv", "b.csv"]), usage);
}
