/*
===============================================================================
SQL & 데이터베이스 통합 개인과제

Part 6. 윈도우 함수를 활용한 영업부서별 판매 상위 제품 분석
===============================================================================

[과제 개요 및 실무 시나리오]
부서별 제품 판매 실적과 순위, 판매 비중을 분석하여 주요 관리 제품을 파악합니다.

[과제 목표]
GROUP BY, DENSE_RANK, 윈도우 SUM 및 CTE 또는 서브쿼리 활용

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
문제 6-1. 윈도우 함수를 활용한 영업부서별 판매 상위 제품 분석
===============================================================================
[필수 요구사항]
1. base_sales View를 사용하세요.
2. GROUP BY로 영업부서별·제품별 판매금액 합계(product_sales)를 계산하세요.
3. DENSE_RANK()로 부서별 독립 순위(product_rank)를 계산하세요.
   판매금액 내림차순으로 순위를 부여하고 동점은 동일 순위로 처리하세요.
4. SUM() 윈도우 함수로 제품별 판매 비중을 계산하세요.
   product_sales_ratio = (부서별 제품 판매금액 / 부서 전체 판매금액) * 100
5. CTE 또는 서브쿼리로 순위 3위 이내 제품만 조회하세요. 공동 순위는 모두 포함하세요.
6. 다음 7개 컬럼을 출력하세요.
   sales_dept_id, sales_dept_name, product_id, product_name,
   product_sales, product_rank, product_sales_ratio
7. 판매 비중은 소수점 둘째 자리까지 표시하세요.
8. sales_dept_id, product_rank, product_id 순으로 모두 오름차순 정렬하세요.

[참고 SQL]
GROUP BY, SUM(), DENSE_RANK() OVER (...), PARTITION BY, WITH ... AS (...)
===============================================================================
*/

-- 6-1. 영업부서별 판매 상위 제품 분석 SQL 작성
WITH dept_prod AS (
	SELECT 
		sales_dept_id, product_id, 
		sum(sale_amount) as product_sales
	FROM base_sales
	group by sales_dept_id, product_id
),
dept_prod2 as (
	select b.*, sd.sales_dept_name, pd.product_name from dept_prod as b
	left join sales_departments as sd
		on b.sales_dept_id = sd.sales_dept_id
	left join products as pd
		on b.product_id = pd.product_id
),
dp_rank AS (
	SELECT
		sales_dept_id, sales_dept_name, product_id, product_name,
		product_sales,
		dense_rank() OVER (PARTITION BY sales_dept_id order by product_sales desc) AS product_rank,
		round((product_sales / (sum(product_sales) OVER (PARTITION BY sales_dept_id))) * 100, 2) AS product_sales_ratio
	FROM dept_prod2
)
SELECT sales_dept_id, sales_dept_name, product_id, product_name, 
	product_sales, product_rank, product_sales_ratio
FROM dp_rank
WHERE product_rank <= 3
ORDER BY sales_dept_id, product_rank, product_id;

-- 해석에 필요한 추가 확인 SQL 작성 (필요한 경우)


/* ============================================================================
[필수 설명 및 결과 해석]
1. 각 영업부서에서 판매금액이 가장 높은 제품을 제시하세요.
답변: 
|부서|1위 제품|
|---|---|
|수도권병원1팀|인펙트주|
|수도권병원2팀|프로바이오캡슐|
|영남영업팀|글루코밸런스정|
|호남영업팀|인펙트주|
|충청영업팀|인펙트주|
|강원영업팀|리피다운정 20mg|
|온라인사업팀|리피다운정 20mg|

2. 여러 부서에서 높은 순위를 나타내는 동일 제품과 판매 특성을 설명하세요.
답변: 
- 인펙트주: 수도권병원1팀, 호남영업팀, 충청영업팀 3곳에서 1위다. 각 부서에서 2위와의 차이가 약 3%, 1%, 0.3%다. 판매 비중은 각각 13.81%, 11.87%, 17.4%다. 인펙트주가 여러 부서에서 1위를 했지만 2위와의 차이를 보면 우연일 가능성이 높다.
- 리피다운정 20mg: 강원영업팀, 온라인사업팀 2곳에서 1위다. 각 부서에서 2위와의 차이는 약 4%, 12%다. 온라인 사업팀에서는 확실히 이 제품이 주력 상품임을 알 수 있다. 하지만 강원영업팀애서 동일하게 분석할 수는 없다.

3. 1위 제품 판매 비중이 가장 높은 부서를 확인하고 판매 집중도 관점에서 설명하세요.
답변: 
온라인사업팀의 리피다운정20mg이 28.08%로 가장 크다. 이 제품은 온라인사업팀 부서의 판매 중 큰 양을 차지하고 어떤 부서에서도 볼 수 없는 집중도다.

4. 판매금액이 높은 제품을 수익성이 높다고 판단할 수 있는지와 필요한 추가 데이터를 설명하세요.
답변: 
수익성을 평가하려면 그 제품을 생산하거나 가져오는데 드는 비용을 같이 고려해야 하므로 판매 금액이 높다고 수익성이 높다 판단할 수 없다.

===============================================================================
*/

/*
[제출 전 확인]
[ ] 부서 및 제품 기준으로 집계했다.
[ ] 부서별 순위를 윈도우 함수로 계산하고 동점은 동일 순위로 처리했다.
[ ] 윈도우 함수 계산 후 3위 이내 제품을 추출했다.
[ ] 판매 비중의 분모는 상위 제품만이 아닌 부서 전체 판매금액이다.
[ ] 출력 컬럼, 반올림 및 정렬 조건을 충족했다.
[ ] 실제 지표를 근거로 해석하고 활용 조건과 한계를 설명했다.
[ ] 실행 결과 또는 화면 캡처와 SQL 파일을 GitHub에 제출했다.
*/
