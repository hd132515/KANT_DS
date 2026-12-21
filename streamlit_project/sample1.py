import pandas as pd
import streamlit as st

df = pd.DataFrame({
    "month": ["Jan", "Feb", "Mar", "Apr"],
    "sales": [120, 135, 128, 150]
})

st.title("월별 매출 분석 입니다")

st.metric("총 매출액", df["sales"].sum())
st.dataframe(df)

st.line_chart(df.set_index("month"))

st.stop()
