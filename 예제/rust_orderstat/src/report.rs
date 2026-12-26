//! 분류별로 세고, 보고서 줄을 만든다. CSV와 파일은 모른다.

use std::collections::BTreeMap;

use crate::parser::Order;

/// 분류 하나(또는 전체)의 숫자
#[derive(Debug, Default)]
struct Tally {
    total: u64,
    served: u64,
    make_sec: u64,
}

impl Tally {
    fn add(&mut self, order: &Order) {
        self.total += 1;
        if order.served {
            self.served += 1;
            self.make_sec += u64::from(order.make_sec);
        }
    }

    fn cancel_rate(&self) -> f64 {
        if self.total == 0 {
            return 0.0;
        }
        (self.total - self.served) as f64 * 100.0 / self.total as f64
    }

    fn average_make(&self) -> u64 {
        if self.served == 0 {
            return 0;
        }
        (self.make_sec as f64 / self.served as f64).round() as u64
    }

    fn line(&self, name: &str) -> String {
        format!(
            "{name} 전체={} 완성={} 취소율={:.1}% 평균제조={}초",
            self.total,
            self.served,
            self.cancel_rate(),
            self.average_make(),
        )
    }
}

#[derive(Debug, Default)]
pub struct Report {
    categories: BTreeMap<String, Tally>,
    all: Tally,
}

impl Report {
    pub fn add(&mut self, order: Order) {
        self.all.add(&order);
        match self.categories.get_mut(&order.category) {
            Some(tally) => tally.add(&order),
            None => {
                let mut tally = Tally::default();
                tally.add(&order);
                self.categories.insert(order.category, tally);
            }
        }
    }

    pub fn lines(&self) -> Vec<String> {
        let mut lines: Vec<String> = self
            .categories
            .iter()
            .map(|(name, tally)| tally.line(name))
            .collect();
        lines.push(self.all.line("합계"));
        lines
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn lines_for(orders: &[(&str, u32, bool)]) -> Vec<String> {
        let mut report = Report::default();
        for &(category, make_sec, served) in orders {
            report.add(Order {
                category: category.to_string(),
                make_sec,
                served,
            });
        }
        report.lines()
    }

    #[test]
    fn 분류_이름_순서로_쓰고_합계를_붙인다() {
        assert_eq!(
            lines_for(&[
                ("coffee", 100, true),
                ("bakery", 60, true),
                ("coffee", 0, false)
            ]),
            [
                "bakery 전체=1 완성=1 취소율=0.0% 평균제조=60초",
                "coffee 전체=2 완성=1 취소율=50.0% 평균제조=100초",
                "합계 전체=3 완성=2 취소율=33.3% 평균제조=80초",
            ]
        );
    }

    #[test]
    fn 평균은_반올림한다() {
        assert!(
            lines_for(&[("blended", 320, true), ("blended", 275, true)])[0]
                .ends_with("평균제조=298초")
        );
    }

    #[test]
    fn 완성이_없거나_주문이_없어도_0으로_나누지_않는다() {
        assert_eq!(
            lines_for(&[("blended", 0, false)])[0],
            "blended 전체=1 완성=0 취소율=100.0% 평균제조=0초"
        );
        assert_eq!(
            lines_for(&[]),
            ["합계 전체=0 완성=0 취소율=0.0% 평균제조=0초"]
        );
    }
}
