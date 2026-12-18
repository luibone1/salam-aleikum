from sqlalchemy import ForeignKey, String, create_engine, select

from sqlalchemy.orm import DeclarativeBase, Mapped, Session, mapped_column, relationship


class Base(DeclarativeBase):
    pass


class Author(Base):
    __tablename__ = "authors"

    id: Mapped[int] = mapped_column(primary_key=True)

    name: Mapped[str] = mapped_column(String(100), unique=True)

    books: Mapped[list["Book"]] = relationship(back_populates="author")

class Book(Base):
    __tablename__ = "library_books"

    id: Mapped[int] = mapped_column(primary_key=True)

    title: Mapped[str] = mapped_column(String(200))

    year: Mapped[int]

    author_id: Mapped[int] = mapped_column(ForeignKey("authors.id"))

    author: Mapped["Author"] = relationship(back_populates="books")


def print_report(session: Session) -> None:

    stmt = select(Author).order_by(Author.name)
    authors = session.scalars(stmt).all()

    authors_without_books = []

    for author in authors:

        sorted_titles = sorted(book.title for book in author.books)

        print(f"{author.name} ({len(sorted_titles)}): {sorted_titles}")

        if not author.books:
            
            authors_without_books.append(author.name)

    print(f"წიგნის გარეშე: {authors_without_books}")


def books_of(session: Session, author_name: str) -> list[str]:

    stmt = (

        select(Book)
        .join(Book.author)
        .where(Author.name == author_name)
        .order_by(Book.year.asc())
    )
    books = session.scalars(stmt).all()
    return [f"{book.title} ({book.year})" for book in books]

def main() -> None:

    engine = create_engine("sqlite:///:memory:")
    Base.metadata.create_all(engine)

    with Session(engine) as session:

        amirejibi = Author(name="ჭაბუა ამირეჯიბი")
        gamsakhurdia = Author(name="კონსტანტინე გამსახურდია")
        javakhishvili = Author(name="მიხეილ ჯავახიშვილი")

        amirejibi.books = [
            Book(title="დათა თუთაშხია", year=1975),
            Book(title="გორა მბორგალი", year=1994),
        ]

        jaqos_khiznebi = Book(title="ჯაყოს ხიზნები", year=1925)
        gamsakhurdia.books = [
            Book(title="მთვარის მოტაცება", year=1935),
            jaqos_khiznebi,
        ]

        session.add_all([amirejibi, gamsakhurdia, javakhishvili])

        session.commit()

        print_report(session)

        print(f"ამირეჯიბი: {books_of(session, 'ჭაბუა ამირეჯიბი')}")

        print("--- გასწორების შემდეგ ---")

        jaqos_khiznebi.author = javakhishvili
        session.commit()

        print_report(session)


if __name__ == "__main__":
    main()
