class Api::TeamsController < ApplicationController
  # GET /api/teams
  def index
    teams = Team.includes(:wallet).all

    render json: {
      teams: teams.map do |team|
        {
          id: team.id,
          name: team.name,
          description: team.description,
          wallet: {
            id: team.wallet.id,
            balance: team.wallet.balance
          }
        }
      end
    }
  end

  # GET /api/teams/:id
  def show
    team = find_team
    return unless team

    render json: {
      team: {
        id: team.id,
        name: team.name,
        description: team.description,
        wallet: {
          id: team.wallet.id,
          balance: team.wallet.balance,
          calculated_balance: team.wallet.calculated_balance
        }
      }
    }
  end

  # POST /api/teams
  def create
    team = Team.new(team_params)

    if team.save
      render json: {
        message: 'Team created successfully',
        team: {
          id: team.id,
          name: team.name,
          description: team.description,
          wallet: {
            id: team.wallet.id,
            balance: team.wallet.balance
          }
        }
      }, status: :created
    else
      render_validation_errors(team)
    end
  end

  # PUT /api/teams/:id
  def update
    team = find_team
    return unless team

    if team.update(team_params)
      render json: {
        message: 'Team updated successfully',
        team: {
          id: team.id,
          name: team.name,
          description: team.description
        }
      }
    else
      render_validation_errors(team)
    end
  end

  private

  def find_team
    Team.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render_error('Team not found', :not_found)
    nil
  end

  def team_params
    params.require(:team).permit(:name, :description)
  end
end
