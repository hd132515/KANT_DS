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
