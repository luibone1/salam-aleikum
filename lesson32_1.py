import streamlit as st

st.title("👋 მისალმების ბარათი")

name = st.text_input("სახელი")
age = st.number_input("ასაკი", min_value=1, max_value=120, value=20, step=1)
city = st.selectbox("ქალაქი", ["თბილისი", "ბათუმი", "ქუთაისი", "რუსთავი"])

if st.button("მისალმება"):
  clean_name = name.strip()
  if not clean_name:
    st.warning("გთხოვთ, შეიყვანოთ სახელი.")
  else:
    st.success(f"გამარჯობა, {clean_name}! ასაკი: {age}, ქალაქი: {city}.")
    if age < 18:
      st.info("შენ ჯერ არასრულწლოვანი ხარ 🙂")
