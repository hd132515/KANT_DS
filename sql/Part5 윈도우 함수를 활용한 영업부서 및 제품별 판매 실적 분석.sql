/*
===============================================================================
SQL & 데이터베이스 통합 개인과제

Part 5. 윈도우 함수를 활용한 영업부서 및 제품별 판매 실적 분석
===============================================================================

[과제 개요 및 실무 시나리오]
개별 거래를 유지하면서 부서 평균과 전체 판매금액 및 거래 비중을 분석합니다.

[과제 목표]
윈도우 함수, CASE WHEN 및 비즈니스 지표 해석

[사용 환경]
- PostgreSQL, DBeaver

[데이터베이스 준비 안내]
Part 0 SQL을 실행하여 관계형 테이블을 준비하세요.
분석 기간: 2025-04-01 이상, 2025-07-01 미만
반품을 제외한 모든 판매 거래를 분석합니다. 결제 상태는 제한하지 않습니다.
할인 등이 반영된 sale_amount를 사용하며 기존 테이블을 수정하거나 삭제하지 않습니다.

[사용 데이터]
- 원본 파일: 제약회사_제품판매_데이터.csv
- 테이블: sales, products, product_groups, customers, sales_departments

[제출 결과물]
- 문제별 SQL 코드, 실행 결과 또는 화면 캡처
- 검증 결과 및 판단 근거, 필수 설명(주석)
- 기존 Part 1~3과 동일한 GitHub 저장소에 제출

[실행 전 확인]
Part 4를 먼저 완료하고 base_sales View가 존재하는지 확인하세요.
===============================================================================
*/

/* ============================================================================
문제 5-1. 윈도우 함수를 활용한 영업부서 및 제품별 판매 실적 분석
===============================================================================
[필수 요구사항]
1. Part 4에서 생성한 base_sales View를 사용하세요.
2. AVG(), SUM() 윈도우 함수로 다음 값을 계산하세요.
   dept_avg_sales: 부서 평균 거래 판매금액
   dept_total_sales: 부서 전체 판매금액
   sales_diff = sale_amount - dept_avg_sales
   sales_ratio = (sale_amount / dept_total_sales) * 100
3. CASE WHEN으로 sales_level을 생성하세요.
   평균 초과: 개별 금액 > 부서 평균
   평균 동일: 개별 금액 = 부서 평균
   평균 미만: 개별 금액 < 부서 평균
4. 다음 10개 컬럼을 출력하세요.
   sale_id, sale_date, sales_dept_name, product_name, sale_amount,
   dept_avg_sales, dept_total_sales, sales_diff, sales_ratio, sales_level
5. 평균, 차이, 비중은 소수점 둘째 자리까지 표시하세요.
   평균 초과 여부는 반올림 전 값으로 판단하세요.
6. sales_dept_id 오름차순, sale_amount 내림차순, sale_id 오름차순으로 정렬하세요.
7. 결과 행 수가 base_sales 행 수와 동일한지 확인하세요.

[유의사항]
정수 나눗셈 및 분모가 0인 경우를 고려하세요.
===============================================================================
*/

-- 5-1. 개별 거래의 영업부서 평균 대비 판매 실적 분석 SQL 작성
with dept_info as (
	select 
		sale_id, sales_dept_id, sale_date, sales_dept_name, product_name, sale_amount,
		avg(sale_amount) OVER (PARTITION BY sales_dept_name) AS dept_avg_sales, 
		sum(sale_amount) OVER (PARTITION BY sales_dept_name) AS dept_total_sales
	from base_sales
)

SELECT 
	sale_id, sale_date, sales_dept_name, product_name, sale_amount,
	round(dept_avg_sales, 2) as dept_avg_sales,
	round(dept_total_sales, 2) as dept_total_sales,
	round(sale_amount - dept_avg_sales, 2) AS sales_diff, 
	case 
		when dept_total_sales = 0 then null
		else round((sale_amount::numeric / dept_total_sales) * 100, 2)
	end AS sales_ratio, 
	CASE 
		WHEN sale_amount > dept_avg_sales THEN '평균 초과'
		WHEN sale_amount = dept_avg_sales THEN '평균 동일'
		WHEN sale_amount < dept_avg_sales THEN '평균 미만'
	END AS sales_level
FROM dept_info
order by sales_dept_id asc, sale_amount desc, sale_id asc;


-- 분석 결과와 base_sales의 행 수 비교 SQL 작성
select (select count(*) from base_sales), 
(select count(*) from (
	with dept_info as (
		select 
			sale_id, sales_dept_id, sale_date, sales_dept_name, product_name, sale_amount,
			avg(sale_amount) OVER (PARTITION BY sales_dept_name) AS dept_avg_sales, 
			sum(sale_amount) OVER (PARTITION BY sales_dept_name) AS dept_total_sales
		from base_sales
	)
	
	SELECT 
		sale_id, sale_date, sales_dept_name, product_name, sale_amount,
		round(dept_avg_sales, 2) as dept_avg_sales,
		round(dept_total_sales, 2) as dept_total_sales,
		round(sale_amount - dept_avg_sales, 2) AS sales_diff, 
		round((sale_amount::numeric / dept_total_sales) * 100, 2) AS sales_ratio, 
		CASE 
			WHEN sale_amount > dept_avg_sales THEN '평균 초과'
			WHEN sale_amount = dept_avg_sales THEN '평균 동일'
			WHEN sale_amount < dept_avg_sales THEN '평균 미만'
		END AS sales_level
	FROM dept_info
	order by sales_dept_id asc, sale_amount desc, sale_id asc
	) as kk
);
-- 해석에 필요한 추가 확인 SQL 작성 (필요한 경우)


/* ============================================================================
[필수 설명 및 결과 해석]
1. 평균 거래 판매금액이 가장 높은 부서와 낮은 부서 및 각각의 평균을 제시하세요.
답변: 
- 판매금액 가장 높은 부서: 충청영업팀(1,560,650.13원)
- 판매금액 가장 낮은 부서: 강원영업팀(618,447.81원)

2. 한 부서를 선택하여 판매 비중이 가장 높은 거래의 비중과 의미를 설명하세요.
답변: 
- 선택 부서: 수도권병원1팀
- 최대 판매비중: 13.81%
- 최대 판매비중 정보: 이름=인펙트주
- 의미: 해당 부서 주력 매출원

3. 평균 거래 판매금액 1위 부서가 전체 판매금액도 1위인지 거래 건수와 관련지어 설명하세요.
답변: 
- 답: No
- 이유: 평균 거래 판매 금액은 동일 전체 판매 금액인 두 집단이 있을 때 거래 건수가 적으면 더 높다. 거래 건수가 2배 많고 총 판매금액이 2배이면 평균은 여전히 동일하다.

4. 평균 및 전체 판매금액만으로 업무 성과를 평가할 때의 한계를 설명하세요.
답변: 
- 평균만으로 업무 성과를 평가: 거래당 매출 효율을 알 수는 있지만 전체 양을 알 수는 없다. 효율이 좋아도 대량 판매가 안되면 전체 매출이 적다는 의미다.
- 전체만으로 업무 성과를 평가: 궁극적인 비즈니스 목표를 바로 알 수 있지만 효율을 알 수는 없다. 비즈니스의 질을 평가하려면 평균을 아는 것이 중요.

===============================================================================
*/

/*
[제출 전 확인]
[ ] AVG와 SUM을 윈도우 함수로 사용했다.
[ ] PARTITION BY 기준은 영업부서 ID이다.
[ ] 개별 거래 행을 유지하고 결과 행 수를 검증했다.
[ ] 판매 비중의 분모는 부서 전체 판매금액이다.
[ ] 차이, 분류, 반올림 및 정렬 조건을 충족했다.
[ ] 실제 수치로 지표와 성과 평가의 한계를 설명했다.
[ ] 실행 결과 또는 화면 캡처와 SQL 파일을 GitHub에 제출했다.
*/
