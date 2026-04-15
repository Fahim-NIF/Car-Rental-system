#!/usr/bin/env bash

ADMIN_PASS="admin"

# Ensure files exist
for f in users.txt pending.txt cars.txt rental_log.txt payment_log.txt; do
  [ -f "$f" ] || touch "$f"
done

separator() { echo "----------------------------------------"; }

main_menu() {
  while true; do
    echo "=============================="
    echo "🚗 Smart Car Rental System"
    echo "1. Admin Panel"
    echo "2. User Panel"
    echo "3. View Cars"
    echo "4. Exit"
    echo "=============================="
    read -p "Choose an option: " choice
    case "$choice" in
      1) admin_login ;;
      2) user_entry ;;
      3) view_cars ;;
      4) echo "👋 Exiting..."; break ;;
      *) echo "❌ Invalid choice." ;;
    esac
  done
}

#==========================================================

# Show cars table
view_cars() {
  echo "🚗 Cars"
  separator
  printf "%-4s %-15s %-8s %-10s\n" "ID" "Model" "Price" "Status"
  awk '{ printf "%-4s %-15s %-8s %-10s\n", $1, $2, $3, $4 }' cars.txt
  separator
}

#==========================================================

# === Admin: login and menu ===
admin_login() {
  read -s -p "Enter admin password: " password; echo
  if [ "$password" = "$ADMIN_PASS" ]; then
    echo "✅ Admin login successful!"
    admin_menu
  else
    echo "❌ Incorrect password."
  fi
}

admin_menu() {
  while true; do
    echo "=============================="
    echo "🔐 Admin Panel"
    echo "1. Register user"
    echo "2. List pending users"
    echo "3. Authorize pending user"
    echo "4. View all users"
    echo "5. Rental history"
    echo "6. Live rental history"
    echo "7. Back"
    echo "=============================="
    read -p "Choose an option: " adm
    case "$adm" in
      1) register_user ;;
      2) list_pending ;;
      3) authorize_user ;;
      4) view_users ;;
      5) view_rental_history ;;
      6) live_rental_history ;;
      7) break ;;
      *) echo "❌ Invalid choice." ;;
    esac
  done
}

#==========================================================

# Register a user directly as authorized
register_user() {
  echo "📝 Register User (Admin)"
  read -p "Username: " username
  read -p "NID: " nid
  read -p "Mobile: " mobile
  read -p "Password (demo): " password

  # Duplicate checks: NID and mobile must be unique
  if grep -q ":$nid:" users.txt || grep -q ":$nid:" pending.txt; then
    echo "❌ NID already registered."
    return
  fi
  if grep -q ":$mobile:" users.txt || grep -q ":$mobile:" pending.txt; then
    echo "❌ Mobile already registered."
    return
  fi
  if grep -q "^$username:" users.txt; then
    echo "❌ Username already exists."
    return
  fi

  echo "$username:$nid:$mobile:$password:authorized:0" >> users.txt
  echo "✅ User $username registered and authorized."
}

# Show pending users (waiting list)
list_pending() {
  echo "📋 Pending Users (Waiting List)"
  separator
  if [ ! -s pending.txt ]; then
    echo "No pending users."
  else
    printf "%-15s %-15s %-15s %-10s %-8s\n" "Username" "NID" "Mobile" "Status" "Balance"
    awk -F: '{ printf "%-15s %-15s %-15s %-10s %-8s\n", $1, $2, $3, $5, $6 }' pending.txt
  fi
  separator
}

# Authorize a pending user (moves to users.txt)
authorize_user() {
  list_pending
  read -p "Enter username to authorize: " username

  if grep -q "^$username:" pending.txt; then
    line=$(grep "^$username:" pending.txt)
    # Change status from pending to authorized (preserve balance)
    authorized_line=$(echo "$line" | awk -F: 'BEGIN{OFS=":"} { $5="authorized"; print }')
    echo "$authorized_line" >> users.txt
    sed -i "/^$username:/d" pending.txt
    echo "✅ User $username authorized."
  else
    echo "❌ User not found in pending list."
  fi
}

# View all users
view_users() {
  echo "👥 Registered Users"
  separator
  if [ ! -s users.txt ]; then
    echo "No users yet."
  else
    printf "%-15s %-15s %-15s %-10s %-8s\n" "Username" "NID" "Mobile" "Status" "Balance"
    awk -F: '{ printf "%-15s %-15s %-15s %-10s %-8s\n", $1, $2, $3, $5, $6 }' users.txt
  fi
  separator
}

# Full rental history
view_rental_history() {
  echo "📜 Rental History (All)"
  separator
  if [ -s rental_log.txt ]; then
    cat rental_log.txt
  else
    echo "No history yet."
  fi
  separator
}

# Live rental history: show cars currently rented
live_rental_history() {
  echo "📡 Live Rental History (Currently Rented Cars)"
  separator
  printf "%-4s %-15s %-8s %-10s\n" "ID" "Model" "Price" "Status"
  awk '$4 == "Rented" { printf "%-4s %-15s %-8s %-10s\n", $1, $2, $3, $4 }' cars.txt
  separator
}

#==========================================================

# === Admin: login and menu ===
admin_login() {
  read -s -p "Enter admin password: " password; echo
  if [ "$password" = "$ADMIN_PASS" ]; then
    echo "✅ Admin login successful!"
    admin_menu
  else
    echo "❌ Incorrect password."
  fi
}

admin_menu() {
  while true; do
    echo "=============================="
    echo "🔐 Admin Panel"
    echo "1. Register user"
    echo "2. List pending users"
    echo "3. Authorize pending user"
    echo "4. View all users"
    echo "5. Rental history"
    echo "6. Live rental history"
    echo "7. Back"
    echo "=============================="
    read -p "Choose an option: " adm
    case "$adm" in
      1) register_user ;;
      2) list_pending ;;
      3) authorize_user ;;
      4) view_users ;;
      5) view_rental_history ;;
      6) live_rental_history ;;
      7) break ;;
      *) echo "❌ Invalid choice." ;;
    esac
  done
}

#==========================================================

# Register user directly (authorized)
register_user() {
  echo "📝 Register User (Admin)"
  read -p "Username: " username
  read -p "NID: " nid
  read -p "Mobile: " mobile
  read -p "Password: " password

  # Prevent duplicate NID or mobile
  if grep -q ":$nid:" users.txt || grep -q ":$nid:" pending.txt; then
    echo "❌ NID already registered."
    return
  fi
  if grep -q ":$mobile:" users.txt || grep -q ":$mobile:" pending.txt; then
    echo "❌ Mobile already registered."
    return
  fi

  echo "$username:$nid:$mobile:$password:authorized:0" >> users.txt
  echo "✅ User $username registered and authorized."
}

# Show pending users
list_pending() {
  echo "📋 Pending Users"
  separator
  if [ ! -s pending.txt ]; then
    echo "No pending users."
  else
    printf "%-15s %-15s %-15s %-10s %-8s\n" "Username" "NID" "Mobile" "Status" "Balance"
    awk -F: '{ printf "%-15s %-15s %-15s %-10s %-8s\n", $1, $2, $3, $5, $6 }' pending.txt
  fi
  separator
}

# Authorize pending user
authorize_user() {
  list_pending
  read -p "Enter username to authorize: " username
  if grep -q "^$username:" pending.txt; then
    line=$(grep "^$username:" pending.txt)
    authorized_line=$(echo "$line" | awk -F: 'BEGIN{OFS=":"} { $5="authorized"; print }')
    echo "$authorized_line" >> users.txt
    sed -i "/^$username:/d" pending.txt
    echo "✅ User $username authorized."
  else
    echo "❌ User not found in pending list."
  fi
}

# View all users
view_users() {
  echo "👥 Registered Users"
  separator
  if [ ! -s users.txt ]; then
    echo "No users yet."
  else
    printf "%-15s %-15s %-15s %-10s %-8s\n" "Username" "NID" "Mobile" "Status" "Balance"
    awk -F: '{ printf "%-15s %-15s %-15s %-10s %-8s\n", $1, $2, $3, $5, $6 }' users.txt
  fi
  separator
}

# Rental history
view_rental_history() {
  echo "📜 Rental History"
  separator
  if [ -s rental_log.txt ]; then
    cat rental_log.txt
  else
    echo "No history yet."
  fi
  separator
}

# Live rental history
live_rental_history() {
  echo "📡 Live Rental History"
  separator
  printf "%-4s %-15s %-8s %-10s\n" "ID" "Model" "Price" "Status"
  awk '$4 == "Rented" { printf "%-4s %-15s %-8s %-10s\n", $1, $2, $3, $4 }' cars.txt
  separator
}


#==========================================================

# === User entry and menu ===
user_entry() {
  while true; do
    echo "=============================="
    echo "👤 User Panel"
    echo "1. Self-register"
    echo "2. Login"
    echo "3. Back"
    echo "=============================="
    read -p "Choose an option: " u
    case "$u" in
      1) user_register ;;
      2) user_login ;;
      3) break ;;
      *) echo "❌ Invalid choice." ;;
    esac
  done
}

#==========================================================

user_register() {
  echo "📝 Self-Registration"
  read -p "Enter desired username: " username
  read -p "Enter NID number: " nid
  read -p "Enter mobile number: " mobile
  read -p "Create a password: " password

  # Prevent duplicate NID or mobile
  if grep -q ":$nid:" users.txt || grep -q ":$nid:" pending.txt; then
    echo "❌ NID already registered."
    return
  fi
  if grep -q ":$mobile:" users.txt || grep -q ":$mobile:" pending.txt; then
    echo "❌ Mobile number already registered."
    return
  fi

  echo "$username:$nid:$mobile:$password:pending:0" >> pending.txt
  echo "✅ Registration submitted. Awaiting admin approval."
}

#==========================================================

user_login() {
  echo "🔐 User Login"
  read -p "Enter username: " username
  read -s -p "Enter password: " password; echo

  if grep -q "^$username:[^:]*:[^:]*:$password:authorized:" users.txt; then
    echo "✅ Login successful!"
    user_menu "$username"
  else
    echo "❌ Invalid credentials or not authorized yet."
  fi
}


#==========================================================

view_balance() {
  local username="$1"
  balance=$(awk -F: -v u="$username" '$1 == u {print $6}' users.txt)
  echo "💰 Current balance for $username: $balance BDT"
}

#==========================================================

user_menu() {
  local username="$1"
  while true; do
    echo "=============================="
    echo "👤 User: $username"
    echo "1. View balance"
    echo "2. Deposit money"
    echo "3. Rent a car"
    echo "4. Return a car"
    echo "5. View my rental history"
    echo "6. Logout"
    echo "=============================="
    read -p "Choose an option: " um
    case "$um" in
      1) view_balance "$username" ;;
      2) deposit_money "$username" ;;
      3) rent_car_user "$username" ;;
      4) return_car_user "$username" ;;
      5) view_user_history "$username" ;;
      6) echo "👋 Logged out."; break ;;
      *) echo "❌ Invalid choice." ;;
    esac
  done
}


#==========================================================

deposit_money() {
  local username="$1"
  read -p "Enter deposit amount: " amount
  if ! [[ "$amount" =~ ^[0-9]+$ ]]; then
    echo "❌ Invalid amount."
    return
  fi
  awk -F: -v u="$username" -v amt="$amount" 'BEGIN{OFS=":"}
    $1 == u { $6 += amt }
    { print }' users.txt > .users.tmp && mv .users.tmp users.txt
  echo "$(date): $username deposited $amount" >> payment_log.txt
  echo "✅ Deposit successful!"
}

#==========================================================

rent_car_user() {
  local username="$1"
  view_cars
  read -p "Enter Car ID to rent: " rent_id

  status=$(awk -v id="$rent_id" '$1 == id {print $4}' cars.txt)
  price=$(awk -v id="$rent_id" '$1 == id {print $3}' cars.txt)
  balance=$(awk -F: -v u="$username" '$1 == u {print $6}' users.txt)

  if [ "$status" != "Available" ]; then
    echo "❌ Car not available."
    return
  fi

  if [ "$balance" -lt "$price" ]; then
    echo "❌ Insufficient balance. Please deposit at least $price."
    return
  fi

  # Deduct price
  awk -F: -v u="$username" -v price="$price" 'BEGIN{OFS=":"}
    $1 == u { $6 -= price }
    { print }' users.txt > .users.tmp && mv .users.tmp users.txt

  # Mark car rented
  awk -v id="$rent_id" 'BEGIN{OFS=" "}
    $1 == id { $4="Rented" }
    { print }' cars.txt > .cars.tmp && mv .cars.tmp cars.txt

  echo "✅ Car $rent_id rented by $username! Charged $price."
  echo "$(date): RENT $username CarID=$rent_id Price=$price" >> rental_log.txt
}

#==========================================================

return_car_user() {
  local username="$1"
  read -p "Enter Car ID to return: " return_id

  status=$(awk -v id="$return_id" '$1 == id {print $4}' cars.txt)
  if [ "$status" != "Rented" ]; then
    echo "❌ Car is not currently rented."
    return
  fi

  awk -v id="$return_id" 'BEGIN{OFS=" "}
    $1 == id { $4="Available" }
    { print }' cars.txt > .cars.tmp && mv .cars.tmp cars.txt

  echo "✅ Car $return_id returned by $username!"
  echo "$(date): RETURN $username CarID=$return_id" >> rental_log.txt
}

#==========================================================

view_user_history() {
  local username="$1"
  echo "📜 Rental History for $username"
  separator
  grep "$username" rental_log.txt | sed 's/^/• /' || echo "No records."
  separator
}

#==========================================================

return_car_user() {
  local username="$1"
  read -p "Enter Car ID to return: " return_id

  # Check if car exists
  if ! awk -v id="$return_id" '$1 == id {found=1} END{exit !found}' cars.txt; then
    echo "❌ Car ID not found."
    return
  fi

  status=$(awk -v id="$return_id" '$1 == id {print $4}' cars.txt)
  if [ "$status" != "Rented" ]; then
    echo "❌ Car is not currently rented."
    return
  fi

  # Mark car available again
  awk -v id="$return_id" 'BEGIN{OFS=" "}
    $1 == id { $4="Available" }
    { print }' cars.txt > .cars.tmp && mv .cars.tmp cars.txt

  echo "✅ Car $return_id returned by $username!"
  echo "$(date): RETURN $username CarID=$return_id" >> rental_log.txt
  echo "$(date): $username completed payment for Car $return_id" >> payment_log.txt
}

#==========================================================

view_user_history() {
  local username="$1"
  echo "📜 Rental History for $username"
  separator
  grep "$username" rental_log.txt | sed 's/^/• /' || echo "No records."
  separator
}

#==========================================================







main_menu
