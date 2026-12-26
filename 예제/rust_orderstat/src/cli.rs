//! 명령줄과 만나는 곳. 출력할 곳을 밖에서 받아 테스트할 수 있게 한다.

use std::fs::File;
use std::io::{self, BufReader, ErrorKind, Write};

use crate::reader::{self, ReadError};
use crate::report::Report;

/// 종료코드를 돌려준다. 0은 성공, 1은 실패.
/// Err는 화면에 쓰는 것조차 실패했을 때만 나온다.
pub fn run(args: &[String], out: &mut impl Write, err: &mut impl Write) -> io::Result<u8> {
    let [path] = args else {
        writeln!(err, "사용법: orderstat 파일.csv")?;
        return Ok(1);
    };

    match summarize(path, err) {
        Ok(report) => {
            for line in report.lines() {
                writeln!(out, "{line}")?;
            }
            Ok(0)
        }
        Err(ReadError::Io(error)) if error.kind() == ErrorKind::NotFound => {
            writeln!(err, "파일이 없어요: {path}")?;
            Ok(1)
        }
        Err(error) => {
            writeln!(err, "읽을 수 없어요: {path} ({error})")?;
            Ok(1)
        }
    }
}

fn summarize(path: &str, err: &mut impl Write) -> Result<Report, ReadError> {
    let input = BufReader::new(File::open(path)?);
    let mut report = Report::default();

    reader::each_order(input, |number, result| {
        match result {
            Ok(order) => report.add(order),
            Err(reason) => writeln!(err, "건너뜀 {number}행: {reason}")?,
        }
        Ok(())
    })?;
    Ok(report)
}
