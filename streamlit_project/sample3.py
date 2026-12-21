import streamlit as st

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

