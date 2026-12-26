//! 파일을 한 줄씩 읽는다. 무엇을 세는지는 모른다.

use std::fmt;
use std::io::{self, BufRead};

use crate::parser::{self, BadLine, HEADER, Order};

#[derive(Debug)]
pub enum ReadError {
    Io(io::Error),
    BadHeader,
}

impl From<io::Error> for ReadError {
    fn from(error: io::Error) -> Self {
        ReadError::Io(error)
    }
}

impl fmt::Display for ReadError {
    fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {
        match self {
            ReadError::Io(error) => write!(f, "{error}"),
            ReadError::BadHeader => write!(f, "머리글이 {} 이어야 해요", HEADER.join(",")),
        }
    }
}

impl std::error::Error for ReadError {}

/// 한 줄마다 (줄 번호, 읽은 결과)를 on_line에 건넨다. 머리글이 1행이다.
pub fn each_order(
    mut input: impl BufRead,
    mut on_line: impl FnMut(usize, Result<Order, BadLine>) -> io::Result<()>,
) -> Result<(), ReadError> {
    let mut line = Vec::new();

    input.read_until(b'\n', &mut line)?;
    let header = line.strip_prefix(b"\xEF\xBB\xBF").unwrap_or(&line);
    if chomp(header) != HEADER.join(",").as_bytes() {
        return Err(ReadError::BadHeader);
    }

    let mut number = 1;
    loop {
        line.clear();
        if input.read_until(b'\n', &mut line)? == 0 {
            return Ok(());
        }
        number += 1;

        let text = chomp(&line);
        if !text.is_empty() {
            on_line(number, parser::parse(text))?;
        }
    }
}

/// 줄 끝의 \n 또는 \r\n을 뗀다.
fn chomp(line: &[u8]) -> &[u8] {
    let line = line.strip_suffix(b"\n").unwrap_or(line);
    line.strip_suffix(b"\r").unwrap_or(line)
}

#[cfg(test)]
mod tests {
    use super::*;

    fn lines(text: &str) -> Vec<(usize, bool)> {
        let mut seen = Vec::new();
        let text = format!("{}\n{text}", HEADER.join(","));
        each_order(text.as_bytes(), |number, order| {
            seen.push((number, order.is_ok()));
            Ok(())
        })
        .unwrap();
        seen
    }

    #[test]
    fn 빈_줄도_줄_번호에는_들어간다() {
        assert_eq!(lines("\n1,coffee\n"), [(3, false)]);
    }

    #[test]
    fn 윈도우_줄바꿈과_끝_줄바꿈_없음을_받아들인다() {
        assert_eq!(
            lines("1,a,,t,1,0,cancelled\r\n2,a,,t,1,0,cancelled"),
            [(2, true), (3, true)]
        );
    }

    #[test]
    fn 머리글이_다르거나_파일이_비었으면_실패한다() {
        for text in ["", "name,age\nminji,30\n"] {
            let result = each_order(text.as_bytes(), |_, _| Ok(()));
            assert!(matches!(result, Err(ReadError::BadHeader)));
        }
    }
}
