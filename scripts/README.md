## Scripts

R scripts for analysis

## Scripts

- `0a_data_cleaning.R`: data cleaning, saved to songs.rds     
- `0b_quality_analysis.R`: quality analysis on all data and training data
- `1_initial_setup.R`: data splits       
- `2_recipes.R`: recipes for models         
- `3_fit_baseline.R`: baseline/null model fitting       
- `3_tune_alt_bt.R`: feature-engineered boosted tree model tuning        
- `3_tune_alt_knn.R`: feature-engineered k nearest neighbors model tuning        
- `3_tune_alt_linear.R`: feature-engineered linear models tuning (ridge and lasso)
- `3_tune_alt_rf.R`: feature-engineered random forest model tuning         
- `3_tune_bt.R`: standard boosted tree model tuning           
- `3_tune_knn.R`: standard k nearest neighbors model tuning              
- `3_tune_lasso.R`: standard lasso model tuning          
- `3_tune_rf.R`:  standard random forest model tuning             
- `3_tune_ridge.R`: standard ridge model tuning      
- `4_model_analysis.R`: analysis of models from resampling     
- `5_fit_final_model.R`: fitting final standard random forest model
- `6_assess_final_model.R`: assessing final model
