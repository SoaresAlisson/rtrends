
# talvez apagar estas funções? 

test_colname <- function(search_list, col_name) {
  col_names <- search_list |> names()
  col_name %in% col_names
}

test_col_exists <- function(search_list, col_name){
  is.null( search_list[[col_name]] )
}
