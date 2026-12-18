#!/bin/bash
echo "[ WORKSPACES ] new/select/show; terraform.workspace; weak isolation"
echo "[ DIRECTORIES ] envs/<name> + modules/; separate state; recommended"
echo "[ ACCOUNTS ]   strongest boundary; assume_role per environment"
echo "[ GUARDS ]     prompt, account precondition, CI-only prod apply, prevent_destroy"
