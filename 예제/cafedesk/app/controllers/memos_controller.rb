class MemosController < ApplicationController
  before_action :set_memo, only: %i[ show edit update destroy ]

  def index
    @memos = current_user.memos.pinned_first
  end

  def show
  end

  def new
    @memo = Memo.new
  end

  def create
    @memo = current_user.memos.new(memo_params)

    if @memo.save
      redirect_to @memo, notice: t(".saved")
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
  end

  def update
    if @memo.update(memo_params)
      redirect_to @memo, notice: t(".saved"), status: :see_other
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @memo.destroy!
    redirect_to memos_path, notice: t(".removed"), status: :see_other
  end

  private
    def set_memo
      @memo = current_user.memos.find(params.expect(:id))
    end

    def memo_params
      params.expect(memo: [ :title, :body, :pinned, :status ])
    end
end
