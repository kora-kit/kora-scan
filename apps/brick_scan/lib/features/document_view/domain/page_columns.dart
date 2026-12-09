const minPageColumns = 1;
const maxPageColumns = 4;
const defaultPageColumns = 2;

int clampPageColumns(int columns) =>
    columns.clamp(minPageColumns, maxPageColumns);
