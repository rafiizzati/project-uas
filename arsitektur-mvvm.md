
# Arsitektur Aplikasi Ingetin

Aplikasi Ingetin menggunakan pola arsitektur Model-View-ViewModel (MVVM) untuk memisahkan tampilan, pengelolaan logika aplikasi, dan akses database.

```mermaid
flowchart TD
    A["View (UI)<br/>Halaman dan Widget Flutter"]
    B["ViewModel<br/>CourseViewModel dan TaskViewModel"]
    C["Repository<br/>CourseRepository dan TaskRepository"]
    D["Database Helper<br/>SQLite"]
    E[("Database<br/>tugas_kuliah.db")]

    A <-->|"Interaksi dan pembaruan tampilan"| B
    B <-->|"Permintaan dan hasil data"| C
    C <-->|"Operasi CRUD"| D
    D <-->|"Query dan hasil query"| E
```
