import streamlit as st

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
