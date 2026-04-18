from flask import Flask, render_template, request, redirect, session, flash
import mysql.connector

app = Flask(__name__)
app.secret_key = "super_secret_key"  # Required for session management

def get_db_connection():
    return mysql.connector.connect(
        host="localhost",
        user="root",
        password="Manyamestha@19",
        database="stock_portfolio"
    )

@app.route('/')
def home():
    if 'user_id' in session:
        return redirect('/dashboard')
    return render_template('login.html')

@app.route('/login', methods=['POST'])
def login():
    email = request.form['email']
    password = request.form['password']

    db = get_db_connection()
    cursor = db.cursor(dictionary=True)

    cursor.execute("SELECT * FROM users WHERE email=%s AND password=%s", (email, password))
    user = cursor.fetchone()

    cursor.close()
    db.close()

    if user:
        session['user_id'] = user['user_id']
        return redirect("/dashboard")
    return "Invalid login"

@app.route('/logout')
def logout():
    session.pop('user_id', None)
    return redirect('/')

@app.route('/dashboard')
def dashboard():
    if 'user_id' not in session:
        return redirect('/')
        
    user_id = session['user_id']

    db = get_db_connection()
    cursor = db.cursor(dictionary=True)

    cursor.execute("SELECT * FROM users WHERE user_id=%s", (user_id,))
    user = cursor.fetchone()

    cursor.execute("""
        SELECT s.stock_symbol, p.total_quantity, p.avg_price
        FROM portfolio p
        JOIN stocks s ON p.stock_id = s.stock_id
        WHERE p.user_id=%s
    """, (user_id,))
    portfolio = cursor.fetchall()

    cursor.close()
    db.close()

    return render_template('dashboard.html', user=user, portfolio=portfolio)

@app.route('/buy', methods=['GET','POST'])
def buy():
    if 'user_id' not in session:
        return redirect('/')
        
    user_id = session['user_id']

    if request.method == 'POST':
        stock_id = request.form['stock_id']
        qty = int(request.form['quantity'])

        db = get_db_connection()
        cursor = db.cursor(dictionary=True)

        try:
            # 1. Fetch current stock price
            cursor.execute("SELECT current_price FROM stocks WHERE stock_id=%s", (stock_id,))
            stock = cursor.fetchone()
            if not stock:
                raise Exception("Stock not found")

            price = stock['current_price']
            total_cost = price * qty

            # 2. Check user balance
            cursor.execute("SELECT balance FROM users WHERE user_id=%s", (user_id,))
            user = cursor.fetchone()
            if user['balance'] < total_cost:
                raise Exception("Insufficient balance")

            # 3. Deduct balance
            new_balance = user['balance'] - total_cost
            cursor.execute("UPDATE users SET balance=%s WHERE user_id=%s", (new_balance, user_id))

            # 4. Insert transaction
            cursor.execute("""
                INSERT INTO transactions (user_id, stock_id, quantity, price, transaction_type)
                VALUES (%s, %s, %s, %s, %s)
            """, (user_id, stock_id, qty, price, 'BUY'))

            # 5. Update portfolio
            cursor.execute("SELECT * FROM portfolio WHERE user_id=%s AND stock_id=%s", (user_id, stock_id))
            portfolio = cursor.fetchone()

            if portfolio:
                new_qty = portfolio['total_quantity'] + qty
                new_avg_price = ((portfolio['avg_price'] * portfolio['total_quantity']) + (price * qty)) / new_qty
                cursor.execute("""
                    UPDATE portfolio SET total_quantity=%s, avg_price=%s
                    WHERE user_id=%s AND stock_id=%s
                """, (new_qty, new_avg_price, user_id, stock_id))
            else:
                cursor.execute("""
                    INSERT INTO portfolio (user_id, stock_id, total_quantity, avg_price)
                    VALUES (%s, %s, %s, %s)
                """, (user_id, stock_id, qty, price))

            db.commit()
            flash("Stock purchased successfully!", "success")
        except Exception as e:
            db.rollback()
            flash(str(e), "error")
        finally:
            cursor.close()
            db.close()

        return redirect("/dashboard")

    return render_template('buy.html')

@app.route('/sell', methods=['GET','POST'])
def sell():
    if 'user_id' not in session:
        return redirect('/')
        
    user_id = session['user_id']

    if request.method == 'POST':
        stock_id = request.form['stock_id']
        qty = int(request.form['quantity'])

        db = get_db_connection()
        cursor = db.cursor(dictionary=True)

        try:
            # 1. Fetch current stock price
            cursor.execute("SELECT current_price FROM stocks WHERE stock_id=%s", (stock_id,))
            stock = cursor.fetchone()
            if not stock:
                raise Exception("Stock not found")

            price = stock['current_price']
            total_revenue = price * qty

            # 2. Check portfolio
            cursor.execute("SELECT * FROM portfolio WHERE user_id=%s AND stock_id=%s", (user_id, stock_id))
            portfolio = cursor.fetchone()
            if not portfolio or portfolio['total_quantity'] < qty:
                raise Exception("Insufficient stock quantity")

            # 3. Add to balance
            cursor.execute("UPDATE users SET balance = balance + %s WHERE user_id=%s", (total_revenue, user_id))

            # 4. Insert transaction
            cursor.execute("""
                INSERT INTO transactions (user_id, stock_id, quantity, price, transaction_type)
                VALUES (%s, %s, %s, %s, %s)
            """, (user_id, stock_id, qty, price, 'SELL'))

            # 5. Update portfolio
            new_qty = portfolio['total_quantity'] - qty
            if new_qty == 0:
                cursor.execute("DELETE FROM portfolio WHERE user_id=%s AND stock_id=%s", (user_id, stock_id))
            else:
                cursor.execute("""
                    UPDATE portfolio SET total_quantity=%s
                    WHERE user_id=%s AND stock_id=%s
                """, (new_qty, user_id, stock_id))

            db.commit()
            flash("Stock sold successfully!", "success")
        except Exception as e:
            db.rollback()
            flash(str(e), "error")
        finally:
            cursor.close()
            db.close()

        return redirect("/dashboard")

    return render_template('sell.html')

if __name__ == '__main__':
    app.run(debug=True)