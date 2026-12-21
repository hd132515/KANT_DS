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
