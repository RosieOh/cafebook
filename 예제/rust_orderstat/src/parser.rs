//! CSV 한 줄을 Order로 바꾼다. 파일과 줄 번호는 모른다.

use std::borrow::Cow;
use std::fmt;

pub const HEADER: [&str; 7] = [
    "id",
    "category",
    "barista",
    "ordered_at",
    "wait_sec",
    "make_sec",
    "result",
];

/// 주문 한 건. 보고서에 필요한 값만 담는다.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Order {
    pub category: String,
    pub make_sec: u32,
    pub served: bool,
}

/// 줄을 읽지 못한 이유
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum BadLine {
    NotUtf8,
    NotCsv,
    ColumnCount(usize),
    EmptyCategory,
    NotNumber { column: &'static str, text: String },
    TooBig { column: &'static str, text: String },
    UnknownResult(String),
}

impl fmt::Display for BadLine {
    fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {
        match self {
            BadLine::NotUtf8 => write!(f, "UTF-8이 아닌 글자가 있음"),
            BadLine::NotCsv => write!(f, "CSV 형식이 아님"),
            BadLine::ColumnCount(found) => {
                write!(f, "칸이 {}개여야 하는데 {found}개", HEADER.len())
            }
            BadLine::EmptyCategory => write!(f, "category가 비어 있음"),
            BadLine::NotNumber { column, text } => write!(f, "{column}가 숫자가 아님: {text:?}"),
            BadLine::TooBig { column, text } => write!(f, "{column}가 너무 큰 수: {text:?}"),
            BadLine::UnknownResult(text) => write!(f, "모르는 result: {text:?}"),
        }
    }
}

impl std::error::Error for BadLine {}

pub fn parse(line: &[u8]) -> Result<Order, BadLine> {
    let line = std::str::from_utf8(line).map_err(|_| BadLine::NotUtf8)?;
    let cells = split_cells(line)?;
    let [_, category, _, _, wait_sec, make_sec, result] = cells.as_slice() else {
        return Err(BadLine::ColumnCount(cells.len()));
    };

    if category.trim_ascii().is_empty() {
        return Err(BadLine::EmptyCategory);
    }
    number("wait_sec", wait_sec)?;

    Ok(Order {
        category: category.to_string(),
        make_sec: number("make_sec", make_sec)?,
        served: served(result)?,
    })
}

fn number(column: &'static str, text: &str) -> Result<u32, BadLine> {
    if text.is_empty() || !text.bytes().all(|byte| byte.is_ascii_digit()) {
        return Err(BadLine::NotNumber {
            column,
            text: text.to_string(),
        });
    }
    text.parse().map_err(|_| BadLine::TooBig {
        column,
        text: text.to_string(),
    })
}

fn served(result: &str) -> Result<bool, BadLine> {
    match result {
        "served" => Ok(true),
        "cancelled" => Ok(false),
        other => Err(BadLine::UnknownResult(other.to_string())),
    }
}

/// 따옴표가 없으면 원본을 빌리고, 있을 때만 새 글자를 만든다.
fn split_cells(line: &str) -> Result<Vec<Cow<'_, str>>, BadLine> {
    if !line.contains('"') {
        return Ok(line.split(',').map(Cow::Borrowed).collect());
    }

    let mut cells = Vec::new();
    let mut rest = line;
    loop {
        let after = if let Some(quoted) = rest.strip_prefix('"') {
            let (cell, after) = read_quoted(quoted)?;
            cells.push(Cow::Owned(cell));
            after
        } else {
            let end = rest.find(',').unwrap_or(rest.len());
            let (cell, after) = rest.split_at(end);
            if cell.contains('"') {
                return Err(BadLine::NotCsv);
            }
            cells.push(Cow::Borrowed(cell));
            after
        };

        if after.is_empty() {
            return Ok(cells);
        }
        rest = after.strip_prefix(',').ok_or(BadLine::NotCsv)?;
    }
}

/// 여는 따옴표 다음부터 읽어 (칸의 내용, 닫는 따옴표 다음)을 돌려준다.
fn read_quoted(mut rest: &str) -> Result<(String, &str), BadLine> {
    let mut cell = String::new();
    loop {
        let (text, after) = rest.split_once('"').ok_or(BadLine::NotCsv)?;
        cell.push_str(text);
        match after.strip_prefix('"') {
            // 따옴표 두 개는 글자로서의 따옴표 하나
            Some(more) => {
                cell.push('"');
                rest = more;
            }
            None => return Ok((cell, after)),
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn reason(line: &[u8]) -> String {
        parse(line).unwrap_err().to_string()
    }

    #[test]
    fn 완성한_주문을_읽는다() {
        let order = parse(b"1,coffee,minji,2026-12-01 09:01:10,12,185,served").unwrap();
        assert_eq!(
            order,
            Order {
                category: "coffee".to_string(),
                make_sec: 185,
                served: true
            }
        );
    }

    #[test]
    fn 취소한_주문은_바리스타가_비어_있어도_된다() {
        assert!(
            !parse(b"2,coffee,,2026-12-01 09:02:44,47,0,cancelled")
                .unwrap()
                .served
        );
    }

    #[test]
    fn 깨진_줄은_이유를_알려_준다() {
        assert_eq!(reason(b"12,bakery,hana"), "칸이 7개여야 하는데 3개");
        assert_eq!(
            reason(b"1,coffee,a,t,abc,120,served"),
            r#"wait_sec가 숫자가 아님: "abc""#
        );
        assert_eq!(
            reason(b"1,coffee,a,t,1,-5,served"),
            r#"make_sec가 숫자가 아님: "-5""#
        );
        assert_eq!(
            reason(b"1,coffee,a,t,1,+5,served"),
            r#"make_sec가 숫자가 아님: "+5""#
        );
        assert_eq!(
            reason(b"1,coffee,a,t,1,1_000,served"),
            r#"make_sec가 숫자가 아님: "1_000""#
        );
        assert_eq!(reason(b"1,,a,t,1,5,served"), "category가 비어 있음");
        assert_eq!(reason(b"1,coffee,a,t,1,5,lost"), r#"모르는 result: "lost""#);
        assert_eq!(reason(b"1,\"coffee,a,t,1,5,served"), "CSV 형식이 아님");
        assert_eq!(reason(b"1,\xFF,a,t,1,5,served"), "UTF-8이 아닌 글자가 있음");
    }

    #[test]
    fn 너무_큰_수는_따로_알려_준다() {
        assert_eq!(
            reason(b"1,coffee,a,t,1,99999999999,served"),
            r#"make_sec가 너무 큰 수: "99999999999""#
        );
    }

    #[test]
    fn 따옴표_안의_쉼표와_따옴표를_읽는다() {
        let order = parse(r#"7,"coffee, ""디카페인""",minji,t,33,410,served"#.as_bytes()).unwrap();
        assert_eq!(order.category, r#"coffee, "디카페인""#);
    }

    #[test]
    fn 따옴표가_어긋나면_csv가_아니다() {
        assert_eq!(reason(b"1,cof\"fee,a,t,1,5,served"), "CSV 형식이 아님");
        assert_eq!(reason(b"1,\"coffee\"x,a,t,1,5,served"), "CSV 형식이 아님");
    }
}
