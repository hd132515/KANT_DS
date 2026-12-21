import streamlit as st

st.title("My First Streamlit App")

st.header("데이터 분석 웹앱")

st.write("안녕하세요. Streamlit입니다.")
st.write("Python으로 웹앱을 구현합니다.")

st.stop()

################
# AirPassengers 실습
################
import streamlit as st
import pandas as pd

# 날짜 변환
def preprocess(data):

    year = data["time"].astype(int)

    month = (
        (data["time"] - year) * 12
    ).round().astype(int) + 1

    data["date"] = pd.to_datetime({
        "year": year,
        "month": month,
        "day": 1
    })

    data = data[["date", "value"]]
    data = data.sort_values("date")
    data = data.set_index("date")

    return data.asfreq("MS")

# Streamlit과 연결
uploaded_file = st.file_uploader(
    "CSV 파일을 업로드하세요",
    type=["csv"]
)



if uploaded_file is not None:

    raw_data = pd.read_csv(uploaded_file)

    data = preprocess(raw_data)

    st.subheader("시계열 데이터")
    st.dataframe(data)

    st.subheader("월별 항공 승객 수")
    st.line_chart(data["value"])



st.stop()

################
# cs 파일 업로드
################

import streamlit as st
import pandas as pd

st.title("CSV 데이터 분석")

uploaded_file = st.file_uploader(
    "CSV 파일을 업로드하세요",
    type=["csv"]
)

if uploaded_file is not None:
    df = pd.read_csv(uploaded_file)

    st.success("파일 업로드 완료")

    st.subheader("데이터 미리보기")
    st.dataframe(df.head())

    st.subheader("기초 통계량")
    st.dataframe(df.describe())
else:
    st.info("CSV 파일을 업로드하세요.")


st.stop()


################
# 대시보드 레이아웃
################

# import streamlit as st

st.set_page_config(layout="wide")

st.title("데이터 분석 대시보드")

period = st.sidebar.selectbox(
    "예측 기간",
    [1, 3, 6, 12]
)

col1, col2, col3 = st.columns(3)

col1.metric("방문자 수", 10000)
col2.metric("구매 고객 수", 900)
col3.metric("구매 전환율", "9%")

tab1, tab2 = st.tabs(["데이터", "분석 결과"])

with tab1:
    st.write("원본 데이터 표시 영역")

with tab2:
    st.write("분석 결과 표시 영역")

with st.expander("상세 설명"):
    st.write("분석 방법 및 모델 설명")
    
st.stop()

################
# 회귀직선의 변화
################

import streamlit as st
import numpy as np
import pandas as pd

st.title("회귀직선 시뮬레이션")

b0 = st.slider("절편", 20, 80, 50)
b1 = st.slider("기울기", -5.0, 5.0, 3.0)

x = np.arange(0, 11)
y = b0 + b1 * x

df = pd.DataFrame({"X": x, "Y": y})

st.write(f"Y = {b0} + ({b1})X")
st.line_chart(df.set_index("X"))


st.stop()

#####################
# 사용자 입력 실습
#####################

# import streamlit as st

st.title("사용자 입력 실습")

name = st.text_input("이름을 입력하세요")

period = st.selectbox(
    "예측 기간을 선택하세요",
    [1, 3, 6, 12]
)

if st.button("확인"):
    st.write(f"{name}님, 안녕하세요.")
    st.write(f"예측 기간: {period}개월")
    
st.stop()


############################
# 데이터 및 분석 결과 출력
############################
import pandas as pd

df = pd.DataFrame({
    "month": ["Jan", "Feb", "Mar", "Apr"],
    "sales": [120, 135, 128, 150]
})

st.title("월별 매출 분석 입니다")

st.metric("총 매출액", df["sales"].sum())
st.dataframe(df)

st.line_chart(df.set_index("month"))

st.stop()
